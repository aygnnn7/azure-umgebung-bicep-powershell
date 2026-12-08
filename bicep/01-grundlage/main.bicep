targetScope = 'subscription'
param resourceGroupName string
param location string
param tags object 
param contactEmails string = ''
param budgetConfig BudgetConfigType
param policyConfig PolicyConfig
param lockConfig LockConfig

type BudgetConfigType = {
  deployBudget: bool
  budgetAmount: int
  budgetName: string
  startDate: string
}
type PolicyConfig = {
  policyAssignmentName: string
  allowedLocations: array
  vmSkuPolicyAssignmentName: string
  allowedVmSkus: array
}

type LockConfig = {
  deployLock: bool
  lockName: string
}

resource rg 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

module budget './budget.bicep' = if (budgetConfig.deployBudget) {
  name: 'budgetDeployment'
  scope: rg
  params: {
    budgetAmount: budgetConfig.budgetAmount
    budgetName: budgetConfig.budgetName
    contactEmails: contactEmails
    startDate: budgetConfig.startDate
  }

}


module policy './policy.bicep' = {
  name: 'policyDeployment'
  scope: rg
  params: {
    allowedLocations: policyConfig.allowedLocations
    policyAssignmentName: policyConfig.policyAssignmentName
    vmSkuPolicyAssignmentName: policyConfig.vmSkuPolicyAssignmentName
    allowedVmSkus: policyConfig.allowedVmSkus
  }
}


module lock './lock.bicep' = if (lockConfig.deployLock) {
  name: 'lockDeployment'
  scope: rg
  params: {
    lockName: lockConfig.lockName
  }
}
