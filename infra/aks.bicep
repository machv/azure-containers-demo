@description('Location for the AKS cluster')
param location string = resourceGroup().location

@description('AKS cluster name')
param aksName string = 'aks-cluster'

@description('Virtual network name containing the AKS subnet')
param vnetName string

@description('Subnet name to use for AKS (must be created in the VNet)')
param aksSubnetName string = 'aksSubnet'

@description('Node pool VM size')
param agentVMSize string = 'Standard_D2s_v3'

@description('Number of nodes in the default node pool')
param nodeCount int = 3

var aksSubnetId = resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, aksSubnetName)
var dnsPrefix = toLower('${aksName}-dns')

resource aks 'Microsoft.ContainerService/managedClusters@2025-05-01' = {
  name: aksName
  location: location
  identity: {
    type: 'SystemAssigned'
  }

  sku: {
    name: 'Base'
    tier: 'Free'
  }

  properties: {
    dnsPrefix: dnsPrefix
    agentPoolProfiles: [
      {
        name: 'agentpool'
        count: nodeCount
        vmSize: agentVMSize
        osType: 'Linux'
        mode: 'System'
        vnetSubnetID: aksSubnetId
      }
    ]
    networkProfile: {
      networkPlugin: 'azure'
      networkPluginMode: 'overlay'
      //      networkPolicy: 'azure'
      serviceCidr: '10.96.0.0/12'
      podCidr: '192.168.0.0/16'
      dnsServiceIP: '10.96.0.10'
      //      dockerBridgeCidr: '172.17.0.1/16'
      loadBalancerSku: 'standard'
      outboundType: 'loadBalancer'
    }
    enableRBAC: true
  }
}

output aksClusterResourceId string = aks.id
output aksClusterName string = aks.name
output aksSubnetResourceId string = aksSubnetId
output principalId string = aks.identity.principalId
output kubeletPrincipalId string = aks.properties.identityProfile.kubeletidentity.objectId
