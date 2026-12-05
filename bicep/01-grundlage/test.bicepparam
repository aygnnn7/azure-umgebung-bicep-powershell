using './main.bicep'

param location = 'germanywestcentral'
param resourceGroupName = 'rg-mblick-test-gwc-01'
param tags = {
  Umgebung: 'test'
  Projekt: 'mblick-azure'
  Abteilung: 'IT'
  Verantwortlich: 'IT-Admins'
}
