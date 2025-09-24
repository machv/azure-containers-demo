Azure Bicep deployment for VNet + Bastion + Windows 11 VM

This folder contains `main.bicep` (top-level) and `vm.bicep` (VM module).

Quick usage (PowerShell)

1) Create a resource group:

   az group create -n containers -l swedencentral

2) Deploy the Bicep template to the resource group (inline parameters):

   az deployment group create --resource-group containers --template-file ./infra/main.bicep --parameters adminPassword='<YourStrongPassword!23>' adminUsername='azureuser'

   Notes:
   - Replace `<YourStrongPassword!23>` with a strong password that meets Windows password complexity requirements.
   - Passing secrets on the command line is not recommended for production. Consider using an Azure Key Vault reference or a secure parameters file.

3) Alternatively deploy using a parameters file (`params.json`):

   {
     "adminPassword": { "value": "<YourStrongPassword!23>" },
     "adminUsername": { "value": "azureuser" },
     "vmName": { "value": "win11vm" }
   }

   Then run:

   az deployment group create --resource-group myRg --template-file ./infra/main.bicep --parameters @params.json

Useful tips

- If the default Windows 11 image (publisher/offer/sku) is not available in your subscription/region, update the image parameters in `main.bicep` or pass overrides at deployment time (e.g. `--parameters windowsImageSku='some-sku'`).
- Bastion requires the subnet named `AzureBastionSubnet` and a CIDR of at least `/26`.
- The VM is deployed without a public IP; use Azure Bastion for RDP access.
