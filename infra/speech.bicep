resource vnet 'Microsoft.Network/virtualNetworks@2024-07-01' = {
  name: 'vnet-demos-001'
  location: resourceGroup().location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
  }

  resource caeSubnet 'subnets@2024-07-01' = {
    name: 'containerAppsSubnet'
    properties: {
      addressPrefix: '10.0.0.0/24'

      delegations: [
        {
          name: 'delegation'
          properties: {
            serviceName: 'Microsoft.App/environments'
          }
        }
      ]

      serviceEndpoints: [
        {
          service: 'Microsoft.CognitiveServices'
          locations: [
            '*'
          ]
        }
      ]
    }
  }
}

resource speechService 'Microsoft.CognitiveServices/accounts@2025-06-01' = {
  name: 'ais-sample-001'
  location: resourceGroup().location
  kind: 'SpeechServices'
  sku: {
    name: 'S0'
  }
  properties: {
    apiProperties: {}
    customSubDomainName: 'machvcont'
    publicNetworkAccess: 'Enabled'
  
    networkAcls: {
      defaultAction: 'Deny'
      virtualNetworkRules: [
        {
          id: vnet::caeSubnet.id
          ignoreMissingVnetServiceEndpoint: false
        }
      ]
    }
  }
}
