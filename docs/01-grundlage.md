# Teil 1 – Grundlage

## 1. Ziel

Die Grundlage der Azure-Infrastruktur für die Test- und Produktivumgebung wurde aufgebaut. Da das Hauptziel des Projekts eine automatisierte, wiederholbare, flexible und sichere Bereitstellung ist, werden die Werkzeuge Bicep und PowerShell verwendet.

## 2. Dateien

- **main.bicep** – Haupt-Bicep-Datei, die die Ressourcengruppe erstellt und als Orchestrator für die Bicep-Module dient.
- **test.bicepparam** – Parameter der Test-Umgebung.
- **prod.bicepparam** – Parameter der Produktivumgebung.
- **budget.bicep** – Bereitstellung des Budgets.
- **policy.bicep** – Zuweisung von Azure-Richtlinien.
- **lock.bicep** – Erstellung eines Resource Locks.
- **Deploy-Environment.ps1** – Automatisierung des Bereitstellungsprozesses.
- **Remove-Environment.ps1** – Löschen der Ressourcengruppe einer Umgebung.

## 3. Bereitstellung

Es gibt zwei Teile: die Definition und die Bereitstellung von Ressourcen. Die Ressourcen werden einmalig in den Bicep-Dateien definiert. Werte, die je nach Umgebung unterschiedlich sein können, werden als Parameter definiert. Mithilfe dieser Parameter und Bicep-Definitionen werden die Ressourcen über das PowerShell-Skript `Deploy-Environment.ps1` bereitgestellt.

Die Test- und Produktivumgebungen haben ähnliche Strukturen. Nur bestimmte Werte, die die Umgebungen voneinander unterscheiden, sind unterschiedlich. Diese Werte werden als Parameter definiert und vom Benutzer in den Parameterdateien angegeben. Wenn die Konfiguration einer bestimmten Umgebung angepasst werden soll, müssen nur die entsprechenden Parameterwerte geändert werden. 

Mit dem Parameter `-Environment` im Skript `Deploy-Environment.ps1` wählt man die Umgebung aus, in der man die Bereitstellung ausführen möchte. Je nach dem angegebenen Wert wird die entsprechende `.bicepparam-Datei` verwendet.

Vor jeder Bereitstellung wird `-WhatIf` verwendet, um zu prüfen, ob die geplanten Änderungen den Erwartungen entsprechen. Anschließend wird die eigentliche Bereitstellung ausgeführt.

### Test-Umgebung

.\scripts\Deploy-Environment.ps1 -Environment test -ContactEmails "<E-Mail-Adresse>" -WhatIf

.\scripts\Deploy-Environment.ps1 -Environment test -ContactEmails "<E-Mail-Adresse>"

### Produktivumgebung

.\scripts\Deploy-Environment.ps1 -Environment prod -WhatIf

.\scripts\Deploy-Environment.ps1 -Environment prod

## 4. Budget

Für die Test-Umgebung wurde ein monatliches Budget von 25 € eingerichtet, um die Kosten zu überwachen. Sobald 80 % des Budgets erreicht werden, wird eine Benachrichtigung per E-Mail gesendet.

Die Höhe des Budgets wird in der Parameterdatei angegeben. Aus Sicherheitsgründen wird die E-Mail-Adresse direkt beim Aufruf des PowerShell-Skripts als Parameter übergeben und nicht im Repository gespeichert.

Das Budget dient nur zur Kostenüberwachung und verhindert keine weiteren Ausgaben.

## 5. Azure Policy

### Allowed Locations

Für beide Umgebungen wurde die integrierte Azure Policy „Allowed locations“ auf Ressourcengruppen-Ebene zugewiesen.

Das Ziel dieser Richtlinie ist es, die Bereitstellung von Ressourcen auf die erlaubte Region `Germany West Central` zu beschränken.

Die erlaubten Regionen werden in den jeweiligen Parameterdateien definiert. Wenn eine Ressource in einer nicht erlaubten Region bereitgestellt werden soll, wird die Anfrage durch Azure Policy abgelehnt.

### Allowed virtual machine size SKUs

Für beide Umgebungen wurde die integrierte Azure Policy „Allowed virtual machine size SKUs“ auf Ressourcengruppen-Ebene zugewiesen.

Das Ziel dieser Richtlinie ist es, die Kosten zu kontrollieren. Erlaubt ist nur die VM-Größe `Standard_D2ads_v6`, die auch in der Kostenschätzung verwendet wird. So kann keine größere und teurere VM aus Versehen erstellt werden.

Die erlaubten VM-Größen werden in den jeweiligen Parameterdateien definiert.

## 6. Resource Lock

Für die Produktivumgebung wurde ein Resource Lock vom Typ `CanNotDelete` eingerichtet, um die Ressourcen vor versehentlichem Löschen zu schützen.

Der Resource Lock wurde auf Ressourcengruppen-Ebene eingerichtet und gilt somit auch für die darin enthaltenen Ressourcen. Die Ressourcen können weiterhin gelesen und geändert, aber nicht gelöscht werden.

Über die jeweilige Parameterdatei wird festgelegt, ob ein Resource Lock bereitgestellt werden soll. Für die Test-Umgebung wurde kein Resource Lock eingerichtet, damit sie bei Bedarf gelöscht und erneut bereitgestellt werden kann.

## 7. Löschen

`Remove-Environment.ps1` löscht die Ressourcengruppe über ihren Namen, der zum Parameter `-Environment` passt. Die Namen stehen fest im Skript.

Vor dem Löschen wird das Skript mit `-WhatIf` ausgeführt. So sieht man, was gelöscht wird.

Wenn es einen Lock auf der entsprechenden Ressourcengruppe gibt, stoppt das Skript mit einem Fehler. Mit `-RemoveLock` wird der Lock zuerst entfernt und danach die Ressourcengruppe gelöscht.

Wenn die Ressourcengruppe für die angegebene Umgebung nicht existiert, zeigt das Skript eine Warnung und löscht nichts.

```powershell
.\scripts\Remove-Environment.ps1 -Environment test -WhatIf
.\scripts\Remove-Environment.ps1 -Environment test
```

## 8. Nachweise

### Azure Policy – Negativtest

Um die Funktion der Azure Policy zu überprüfen, wurde versucht, ein virtuelles Netzwerk in der Region `North Europe` bereitzustellen.

Die Bereitstellung wurde wie erwartet durch die Azure Policy abgelehnt.

**Ergebnis:**

```text
StatusCode: 403
ReasonPhrase: Forbidden
ErrorCode: RequestDisallowedByPolicy
```

### Azure Policy – Positivtest

Anschließend wurde dasselbe virtuelle Netzwerk in der erlaubten Region `Germany West Central` bereitgestellt.

**Ergebnis:**

```text
Location: germanywestcentral
ProvisioningState: Succeeded
```

Nach dem erfolgreichen Test wurde das virtuelle Netzwerk wieder gelöscht.

### Resource Lock – Löschversuch

Um die Funktion des Resource Locks zu überprüfen, wurde versucht, die Ressourcengruppe der Produktivumgebung zu löschen.

Der Löschvorgang wurde wie erwartet durch den Resource Lock verhindert.

**Ergebnis:**

```text
StatusCode: 409
ReasonPhrase: Conflict
```

### Löschen und Neuaufbau

Zuerst wurde das Skript für die Test-Umgebung mit `-WhatIf` ausgeführt. Danach wurde die Ressourcengruppe gelöscht. Beim zweiten Aufruf gab es die Ressourcengruppe nicht mehr, deshalb zeigte das Skript nur eine Warnung. Anschließend wurde die Test-Umgebung mit `Deploy-Environment.ps1` erneut bereitgestellt.

**Ergebnis:**

```text
Resource group rg-mblick-test-gwc-01 deleted.
WARNING: Resource group rg-mblick-test-gwc-01 does not exist. Nothing to delete.
ProvisioningState: Succeeded
```

Für die Produktivumgebung wurde das Skript ohne `-RemoveLock` ausgeführt. Das Skript hat wegen des Locks gestoppt. Mit `-RemoveLock -WhatIf` wurden zwei geplante Schritte angezeigt: zuerst den Lock entfernen, dann die Ressourcengruppe löschen. Die Produktivumgebung wurde nicht gelöscht.

**Ergebnis:**

```text
Resource group rg-mblick-prod-gwc-01 is locked. Use -RemoveLock to remove the lock first.

What if: Performing the operation "Remove resource lock" on target "lock-mblick-prod-gwc-01".
What if: Performing the operation "Delete resource group" on target "rg-mblick-prod-gwc-01".
```

Damit wurde bestätigt, dass die Azure Policy, der Resource Lock und das Löschen wie erwartet funktionieren.

## 9. Probleme und Lösungen

### West Europe

Der erste Negativtest wurde in der Region `West Europe` durchgeführt. Die Anfrage wurde mit `RequestDisallowedByAzure` abgelehnt. Dieser Fehler kommt nicht von Azure Policy, sondern von Azure selbst: Die Region war für diese Subscription nicht verfügbar. Deshalb wurde der Test in `North Europe` wiederholt. Dort kam der erwartete Fehler `RequestDisallowedByPolicy`.

### @secure() und SecureString

Der Parameter `contactEmails` war in Bicep mit `@secure()` markiert. Azure PowerShell erwartet für solche Parameter einen `SecureString`, das Skript hat aber einen normalen String übergeben. Die Bereitstellung ist mit dem Fehler `Cannot convert String to SecureString` gescheitert.

Lösung: `@secure()` wurde entfernt. Dadurch ist die E-Mail-Adresse im Deployment-Verlauf in Azure sichtbar. Das ist bewusst so entschieden. Im Repository wird die E-Mail-Adresse weiterhin nicht gespeichert.

### Budget bleibt nach dem Löschen

Beim Löschen der Ressourcengruppe wird das Budget nicht mitgelöscht. Bei einer neuen Bereitstellung wird das alte Budget nur aktualisiert. Der Versuch, das Budget mit `Get-AzConsumptionBudget -ResourceGroupName` zu finden, endete mit dem Fehler `422 UnprocessableEntity`. Die Ursache ist vermutlich der Typ der Subscription.

Lösung: Das Löschen des Budgets wurde nicht in das Skript aufgenommen. Das ist kein Problem, weil die nächste Bereitstellung das Budget wieder aktualisiert.