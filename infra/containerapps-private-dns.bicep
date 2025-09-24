@description('The default domain for the Container Apps environment (e.g. env-xyz.azurecontainerapps.io)')
param containerAppsDefaultDomain string

param containerAppsIpAddress string

resource containerAppsPrivateDns 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: containerAppsDefaultDomain
  location: 'global'
}

resource wildcardARecord 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  name: '*'
  parent: containerAppsPrivateDns
  properties: {
    ttl: 300
    aRecords: [
      {
        ipv4Address: containerAppsIpAddress
      }
    ]
  }
}

output containerAppsPrivateDnsZoneName string = containerAppsPrivateDns.name

@description('The resource ID of the virtual network to link with the private DNS zone')
param vnetResourceId string

resource dnsZoneVnetLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  name: 'vnet-link'
  parent: containerAppsPrivateDns
  location: 'global'
  properties: {
    virtualNetwork: {
      id: vnetResourceId
    }
    registrationEnabled: false
  }
}
