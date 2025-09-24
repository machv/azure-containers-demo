@description('Location for all resources')
param location string = resourceGroup().location

@description('Virtual network name')
param vnetName string = 'vnet-containers-001'

@description('Address prefix for virtual network')
param vnetAddressPrefix string = '10.0.0.0/16'

@description('Address prefix for VM subnet')
param vmSubnetPrefix string = '10.0.1.0/24'

@description('Address prefix for Bastion subnet (must be at least /26)')
param bastionSubnetPrefix string = '10.0.2.0/26'

@description('Address prefix for Private Endpoints subnet (size /24)')
param privateEndpointsSubnetPrefix string = '10.0.3.0/24'

@description('Address prefix for Container Apps subnet (delegated, size /24)')
param containerAppsSubnetPrefix string = '10.0.4.0/24'

@description('Address prefix for AKS subnet (size /24)')
param aksSubnetPrefix string = '10.0.5.0/24'

@description('Address prefix for default subnet')
param containerInstancesSubnetPrefix string = '10.0.6.0/24'

@description('Windows VM name')
param vmName string = 'win11-001'

@description('VM size')
param vmSize string = 'Standard_B2ms'

@description('Admin username for the Windows VM')
param vmAdminUsername string = 'azureuser'
@secure()
param vmAdminPassword string

@description('Image publisher for Windows 11 (adjust if your subscription requires a different image)')
param windowsImagePublisher string = 'MicrosoftWindowsDesktop'

@description('Image offer for Windows 11')
param windowsImageOffer string = 'windows-11'

@description('Image sku for Windows 11')
param windowsImageSku string = 'win11-24h2-pro'

@description('Image version')
param windowsImageVersion string = 'latest'

@description('Azure Container Registry name')
param acrName string = 'containersmachv001'

@description('AKS cluster name')
param aksName string = 'aks-containers-001'

@description('Container Apps environment name')
param containerAppsEnvironmentName string = 'cae-containers-001'

resource natPublicIP 'Microsoft.Network/publicIPAddresses@2024-07-01' = {
  name: 'pip-natgw-containers-001'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource natGateway 'Microsoft.Network/natGateways@2024-07-01' = {
  name: 'natgw-containers-001'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIpAddresses: [
      {
        id: natPublicIP.id
      }
    ]
  }
}

// Virtual Network with two subnets: vmSubnet and AzureBastionSubnet
resource vnet 'Microsoft.Network/virtualNetworks@2024-07-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [vnetAddressPrefix]
    }
    subnets: [
      {
        name: 'vmSubnet'
        properties: {
          addressPrefix: vmSubnetPrefix
          natGateway: {
            id: natGateway.id
          }
        }
      }
      {
        // Note: Azure Bastion requires the subnet name to be 'AzureBastionSubnet'
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefix: bastionSubnetPrefix
        }
      }
      {
        name: 'privateEndpointsSubnet'
        properties: {
          addressPrefix: privateEndpointsSubnetPrefix
          privateEndpointNetworkPolicies: 'Disabled'
        }
      }
      {
        name: 'containerAppsSubnet'
        properties: {
          addressPrefix: containerAppsSubnetPrefix

          delegations: [
            {
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
            }
          ]

          natGateway: {
            id: natGateway.id
          }
        }
      }
      {
        name: 'aksSubnet'
        properties: {
          addressPrefix: aksSubnetPrefix
          natGateway: {
            id: natGateway.id
          }
        }
      }
      {
        name: 'containerInstancesSubnet'
        properties: {
          addressPrefix: containerInstancesSubnetPrefix
          natGateway: {
            id: natGateway.id
          }
          delegations: [
            {
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.ContainerInstance/containerGroups'
              }
            }
          ]
        }
      }
    ]
  }
}

// Public IP for Bastion (Standard SKU required)
resource bastionPublicIP 'Microsoft.Network/publicIPAddresses@2024-07-01' = {
  name: 'pip-bastion-containers-001'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

// Azure Bastion Host
resource bastion 'Microsoft.Network/bastionHosts@2021-05-01' = {
  name: 'bastion-containers-001'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    ipConfigurations: [
      {
        name: 'bastionIpConfig'
        properties: {
          subnet: {
            id: '${vnet.id}/subnets/AzureBastionSubnet'
          }
          publicIPAddress: {
            id: bastionPublicIP.id
          }
        }
      }
    ]
  }
}

// Azure Container Registry (ACR)
resource acr 'Microsoft.ContainerRegistry/registries@2025-04-01' = {
  name: acrName
  location: location
  sku: {
    name: 'Premium'
  }
  properties: {
    adminUserEnabled: false
  }
}

// Private DNS zone for ACR Private Endpoint
resource acrPdns 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: 'privatelink.azurecr.io'
  location: 'global'
}

// Link the Private DNS zone to the VNet
resource acrPdnsLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: acrPdns
  name: '${vnetName}-link'
  location: 'global'
  properties: {
    virtualNetwork: {
      id: vnet.id
    }
    registrationEnabled: false
  }
}

// Private Endpoint for the ACR in the privateEndpoints subnet
resource acrPrivateEndpoint 'Microsoft.Network/privateEndpoints@2024-07-01' = {
  name: 'pe-${acrName}'
  location: location
  properties: {
    subnet: {
      id: '${vnet.id}/subnets/privateEndpointsSubnet'
    }

    customNetworkInterfaceName: 'nic-pe-${acrName}-001'

    privateLinkServiceConnections: [
      {
        name: 'acr-privatelink'
        properties: {
          privateLinkServiceId: acr.id
          groupIds: ['registry']
        }
      }
    ]
  }
}

resource acrPrivateDnsZoneGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2021-08-01' = {
  parent: acrPrivateEndpoint
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'config'
        properties: {
          privateDnsZoneId: acrPdns.id
        }
      }
    ]
  }
}

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2022-01-31-preview' = {
  name: 'mi-cae-containers-001'
  location: location
}

// Deploy Container Apps managed environment as a module
module containerAppsModule 'containerapps-env.bicep' = {
  name: 'container-apps'
  params: {
    location: location
    environmentName: containerAppsEnvironmentName
    vnetName: vnetName
    containerAppsSubnetName: 'containerAppsSubnet'
    registryServer: acr.properties.loginServer
    identityId: identity.id
  }
}

// Move the AcrPull assignment to a new module
module containerAppsAcrRoleModule 'acr-role.bicep' = {
  name: 'containerAppsAcrRoleModule'
  params: {
    principalId: containerAppsModule.outputs.principalId
    acrName: acrName
  }
}


module vmModule 'vm.bicep' = {
  name: 'vm-w11'
  params: {
    vmName: vmName
    vmSize: vmSize
    adminUsername: vmAdminUsername
    adminPassword: vmAdminPassword
    windowsImagePublisher: windowsImagePublisher
    windowsImageOffer: windowsImageOffer
    windowsImageSku: windowsImageSku
    windowsImageVersion: windowsImageVersion
    location: location
    vnetId: vnet.id
  }
}

module userAssignedIdentityRole 'acr-role.bicep' = {
  name: 'userAssignedIdentityRole'
  params: {
    principalId: identity.properties.principalId
    acrName: acrName
  }
}

// Deploy AKS cluster as a module so we can wire role assignments
module aksModule 'aks.bicep' = {
  name: 'aks'
  params: {
    location: location
    aksName: aksName
    vnetName: vnetName
    aksSubnetName: 'aksSubnet'
    agentVMSize: 'Standard_D2s_v3'
    nodeCount: 1
  }
}

// Assign AcrPull to the AKS managed identity on the ACR
module aksAcrRole 'acr-role.bicep' = {
  name: 'aksAcrRole'
  params: {
    principalId: aksModule.outputs.principalId
    acrName: acrName
  }
}

module aksKubenetAcrRole 'acr-role.bicep' = {
  name: 'aksKubeletAcrRole'
  params: {
    principalId: aksModule.outputs.kubeletPrincipalId
    acrName: acrName
  }
}

resource aksNetworkContributorRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(vnet.id, aksName, 'NetworkContributor')
  scope: vnet
  properties: {
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      '4d97b98b-1d4f-4787-a291-c67834d212e7'
    ) // Network Contributor
    principalId: aksModule.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}

module containerInstanceModule 'container-instance.bicep' = {
  name: 'containerInstanceModule'
  params: {
    containerInstanceName: 'ci-app-001'
    imageName: '${acr.properties.loginServer}/apps/demo-app:v1.2.1'
    apiImageName: '${acr.properties.loginServer}/apps/demo-api:v1.0.2'
    vnetId: vnet.id
    subnetName: 'containerInstancesSubnet'
    identityId: identity.id
  }
}
