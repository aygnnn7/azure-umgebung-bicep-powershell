targetScope = 'resourceGroup'

param policyAssignmentName string
param allowedLocations array
param vmSkuPolicyAssignmentName string
param allowedVmSkus array

var allowedLocationsPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c'
var allowedVmSkusPolicyId = '/providers/Microsoft.Authorization/policyDefinitions/cccc23c7-8427-4f53-ad12-b6a63eb452b3'

resource allowedLocationsAssignment 'Microsoft.Authorization/policyAssignments@2026-07-01' = {
  name: policyAssignmentName
  properties: {
    policyDefinitionId: allowedLocationsPolicyId
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
  }
}

resource allowedVmSkusAssignment 'Microsoft.Authorization/policyAssignments@2026-07-01' = {
  name: vmSkuPolicyAssignmentName
  properties: {
    policyDefinitionId: allowedVmSkusPolicyId
    parameters: {
      listOfAllowedSKUs: {
        value: allowedVmSkus
      }
    }
  }
}
