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

## 6. Resource Lock

Für die Produktivumgebung wurde ein Resource Lock vom Typ `CanNotDelete` eingerichtet, um die Ressourcen vor versehentlichem Löschen zu schützen.

Der Resource Lock wurde auf Ressourcengruppen-Ebene eingerichtet und gilt somit auch für die darin enthaltenen Ressourcen. Die Ressourcen können weiterhin gelesen und geändert, aber nicht gelöscht werden.

Über die jeweilige Parameterdatei wird festgelegt, ob ein Resource Lock bereitgestellt werden soll. Für die Test-Umgebung wurde kein Resource Lock eingerichtet, damit sie bei Bedarf gelöscht und erneut bereitgestellt werden kann.

## 7. Nachweise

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

Damit wurde bestätigt, dass sowohl die Azure Policy als auch der Resource Lock wie erwartet funktionieren.