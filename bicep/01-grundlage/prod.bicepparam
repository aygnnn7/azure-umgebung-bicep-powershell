using './main.bicep'

param location = 'germanywestcentral'
param resourceGroupName = 'rg-mblick-prod-gwc-01'
param tags = {
  Umgebung: 'prod'
  Projekt: 'mblick-azure'
  Abteilung: 'IT'
  Verantwortlich: 'IT-Admins'
}

param budgetConfig = {
  deployBudget: false 
  budgetAmount: 0
  budgetName: ''
  startDate: ''
}


param policyConfig = {
  allowedLocations: ['germanywestcentral']
  policyAssignmentName: 'allow-gwc'
}

param lockConfig = {
  deployLock: true
  lockName: 'lock-mblick-prod-gwc-01'
}
