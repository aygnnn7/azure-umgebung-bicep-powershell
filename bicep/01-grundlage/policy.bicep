targetScope = 'resourceGroup'

param policyAssignmentName string

var allowedLocatonsPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c'

param allowedLocations array

resource allowedLocationsAssignment 'Microsoft.Authorization/policyAssignments@2026-07-01' = {
  name: policyAssignmentName
  properties: {
    policyDefinitionId: allowedLocatonsPolicyId
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
  }
}
