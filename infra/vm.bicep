@description('Windows VM name')
param vmName string

@description('VM size')
param vmSize string = 'Standard_D2s_v3'

@description('Admin username for the Windows VM')
param adminUsername string

@secure()
@description('Admin password for the Windows VM (secure)')
param adminPassword string

param vnetId string

// Network Interface for the VM (no public IP)
resource nic 'Microsoft.Network/networkInterfaces@2021-05-01' = {
  name: 'nic-${vmName}-001'
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          subnet: {
            id: '${vnetId}/subnets/vmSubnet'
          }
          privateIPAllocationMethod: 'Dynamic'
        }
      }
    ]
  }
}

@description('Location for the VM')
param location string = resourceGroup().location

@description('Image publisher for Windows 11 (adjust if your subscription requires a different image)')
param windowsImagePublisher string = 'MicrosoftWindowsDesktop'

@description('Image offer for Windows 11')
param windowsImageOffer string = 'windows-11'

@description('Image sku for Windows 11')
param windowsImageSku string = 'win11-22h2-pro'

@description('Image version')
param windowsImageVersion string = 'latest'

resource vm 'Microsoft.Compute/virtualMachines@2021-07-01' = {
  name: 'vm-${vmName}'
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
      windowsConfiguration: {
        enableAutomaticUpdates: true
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            primary: true
          }
        }
      ]
    }
    storageProfile: {
      imageReference: {
        publisher: windowsImagePublisher
        offer: windowsImageOffer
        sku: windowsImageSku
        version: windowsImageVersion
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
  }
}

output vmId string = vm.id
