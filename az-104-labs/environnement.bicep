// Exercice 5 (AZ-104) : le même environnement décrit en Infrastructure as Code.
// Exercice de formation : réseau segmenté, NSG et stockage privé. Aucune VM, donc coût presque nul.

@description('Région Azure')
param region string = resourceGroup().location

@description('Adresse IPv4 autorisée en RDP (vide = aucune règle, tout reste fermé)')
param ipAutorisee string = ''

var etiquettes = {
  projet: 'portfolio'
  usage: 'formation'
}

var regleRdp = {
  name: 'Autoriser-RDP-maison'
  properties: {
    priority: 100
    direction: 'Inbound'
    access: 'Allow'
    protocol: 'Tcp'
    sourceAddressPrefix: '${ipAutorisee}/32'
    sourcePortRange: '*'
    destinationAddressPrefix: '*'
    destinationPortRange: '3389'
  }
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-serveurs'
  location: region
  tags: etiquettes
  properties: {
    securityRules: empty(ipAutorisee) ? [] : [regleRdp]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-lab5'
  location: region
  tags: etiquettes
  properties: {
    addressSpace: {
      addressPrefixes: ['10.50.0.0/16']
    }
    subnets: [
      {
        name: 'snet-serveurs'
        properties: {
          addressPrefix: '10.50.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
          defaultOutboundAccess: false
        }
      }
    ]
  }
}

resource compte 'Microsoft.Storage/storageAccounts@2024-01-01' = {
  name: 'stlab5${uniqueString(resourceGroup().id)}'
  location: region
  tags: etiquettes
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    supportsHttpsTrafficOnly: true
  }
}

resource blobs 'Microsoft.Storage/storageAccounts/blobServices@2024-01-01' = {
  parent: compte
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

resource documents 'Microsoft.Storage/storageAccounts/blobServices/containers@2024-01-01' = {
  parent: blobs
  name: 'documents'
  properties: {
    publicAccess: 'None'
  }
}

output compteStockage string = compte.name
