# Azure-Umgebung mit Bicep und PowerShell

Die Sprachhaus Mainblick GmbH ist eine fiktive Sprachschule in Frankfurt am Main. Sie bietet Deutsch- und Englischkurse für Erwachsene an.

Für diese Firma wird eine Azure-Umgebung aufgebaut. Es gibt zwei Umgebungen: In der Test-Umgebung werden Änderungen zuerst getestet. Die Produktiv-Umgebung ist für die Kunden öffentlich erreichbar.

**Status:** Teil 1 – Grundlage: fertig ([Dokumentation](docs/01-grundlage.md)). Als Nächstes: Teil 2 – Identität

## Architektur

![Architekturschema](docs/bilder/architektur.png)

Details: [Entwurf](docs/00-entwurf.md)

## Geplante Teile

1. **Grundlage** – zwei Ressourcengruppen, Budget, Policies für Region und VM-Größe, Resource Lock, Skripte für Bereitstellung und Löschen
2. **Identität** – Benutzer und Gruppen in Entra ID, Rollenzuweisungen nach der Zugriffsmatrix
3. **Netzwerk** – VNet, zwei Subnetze, NSGs, NAT Gateway
4. **Server & Storage** – Linux-VM im Subnetz web, Windows-Server-VM im Subnetz intern, Storage Account, Verbindungstests
5. **Betrieb** – Alert, Backup mit Restore-Test
6. **Dokumentation** – Neuaufbau der Produktiv-Umgebung nur mit dem Code, fertige Dokumentation

## Werkzeuge

- **Bicep** – definiert alle Ressourcen als Code. Dieselben Dateien bauen beide Umgebungen auf, ohne Wiederholung.
- **PowerShell** – wird für die Bereitstellung und das Entfernen von Azure-Ressourcen mit Bicep-Dateien, für die Erstellung von Benutzern und Gruppen in Entra ID und für Tests verwendet.

## Summary (English)

This project builds an Azure environment for a fictional company that offers language courses. All resources are defined with Bicep and deployed with PowerShell. The same code builds a test and a production environment. Status: part 1 (foundation) is done, work in progress.