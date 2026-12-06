targetScope = 'resourceGroup'

@secure()
param contactEmails string
param budgetAmount int
param budgetName string
param startDate string

resource budget 'Microsoft.Consumption/budgets@2026-06-01' = {
  name: budgetName
  properties: {
    amount: budgetAmount
    timePeriod: {
      startDate: startDate
    }
    notifications: {
      contactEmails: {
        contactEmails: [contactEmails]
        enabled: true
        operator: 'GreaterThanOrEqualTo'
        threshold: 80
        thresholdType: 'Actual'
      }
    }
    category: 'Cost'
    timeGrain: 'Monthly'

  }
}
