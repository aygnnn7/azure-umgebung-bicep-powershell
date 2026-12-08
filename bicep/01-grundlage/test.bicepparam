using './main.bicep'

param location = 'germanywestcentral'
param resourceGroupName = 'rg-mblick-test-gwc-01'
param tags = {
  Umgebung: 'test'
  Projekt: 'mblick-azure'
  Abteilung: 'IT'
  Verantwortlich: 'IT-Admins'
}
param budgetConfig = {
  budgetAmount: 25
  budgetName: 'budget-mblick-test-gwc-01'
  deployBudget: true
  startDate: '2026-12-01'
}

param policyConfig = {
  allowedLocations: ['germanywestcentral']
  policyAssignmentName: 'allow-gwc'
  vmSkuPolicyAssignmentName: 'allow-vm-sku'
  allowedVmSkus: ['Standard_D2ads_v6']
}
param lockConfig = {
  deployLock: false
  lockName: ''
}
