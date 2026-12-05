using './main.bicep'

param location = 'germanywestcentral'
param resourceGroupName = 'rg-mblick-prod-gwc-01'
param tags = {
  Umgebung: 'prod'
  Projekt: 'mblick-azure'
  Abteilung: 'IT'
  Verantwortlich: 'IT-Admins'
}
