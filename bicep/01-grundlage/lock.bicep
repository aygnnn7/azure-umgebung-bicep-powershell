targetScope = 'resourceGroup'

param lockName string

resource rgLock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: lockName
  properties: {
    level: 'CanNotDelete'
    notes: 'Protect production resources from accidental deletion.'
  }
}
