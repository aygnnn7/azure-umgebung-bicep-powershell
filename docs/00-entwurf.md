## Szenario

Die Sprachhaus Mainblick GmbH ist eine fiktive Sprachschule in Frankfurt am Main. Sie bietet Deutsch- und Englischkurse für Erwachsene an. Die Firma hat ungefähr 30 Mitarbeiter in drei Abteilungen: Unterricht, Verwaltung und IT.

Bis jetzt laufen die Webseite und das Programm für die Kursverwaltung auf eigenen Servern im Büro. Das Programm für die Kursverwaltung kommt von einer externen Firma. Die Sprachschule will diese Server jetzt in die Cloud bringen und hat Azure gewählt.

In Azure braucht die Sprachschule:
- eine öffentliche Webseite,
- einen internen Server für die Kursverwaltung,
- einen Speicher für Kursmaterialien,
- eine Testumgebung für neue Versionen.

Die Webseite holt die Kursdaten vom internen Server. Deshalb darf nur der Webserver den internen Server erreichen.

Die Sprachschule will ihre bisherigen Programme weiter nutzen und die Server selbst verwalten. Deshalb nutzt sie virtuelle Maschinen (IaaS) und keine fertigen Cloud-Dienste (PaaS oder SaaS).

Nicht Teil des Projekts sind: mehrere Standorte, mehrere Subscriptions, HTTPS mit Zertifikat, eine Verbindung zum alten Büro-Netzwerk (VPN) und der direkte Zugriff der Mitarbeiter auf den internen Server.

## Zugriffsmatrix

| Gruppe | Test-Ressourcengruppe | Produktiv-Ressourcengruppe | Storage Account in Produktiv (Daten) |
|---|---|---|---|
| Leitung | Reader | Reader | kein Zugriff |
| Dienstleister | Contributor | kein Zugriff | kein Zugriff |
| IT-Admins | Contributor | Contributor | Storage Blob Data Contributor |

Die letzte Spalte zeigt den Zugriff auf die Daten im Storage Account von Produktiv. Dort liegen die echten Kursmaterialien.

In der Testumgebung gibt es auch einen Storage Account, aber nur mit Testdaten. Die Dienstleister können ihn als Contributor verwalten. Deshalb liegen dort keine echten Daten.

### Gruppen und Begründung

**Leitung:** Die Schulleiterin und eine Person aus der Buchhaltung. Sie wollen sehen, was in Azure läuft und wie viel es kostet. Sie ändern nichts.

- **Reader in Test und Produktiv:** Sie müssen nur sehen, nicht ändern. So können sie auch nichts aus Versehen löschen.
- **Kein Zugriff auf die Daten im Storage:** Die Kursmaterialien brauchen sie für ihre Arbeit nicht.

**Dienstleister:** Zwei Personen von der externen Firma, die das Programm für die Kursverwaltung macht. Sie installieren neue Versionen in der Testumgebung und testen sie dort.

- **Contributor in Test:** Sie können in der Testumgebung Ressourcen hinzufügen, ändern und löschen, aber nur dort.
- **Kein Zugriff auf Produktiv:** Sie sind nicht von der Sprachschule. Sie brauchen für ihre Arbeit nur die Testumgebung. Die echten Kursmaterialien können sie nicht sehen.

**IT-Admins:** Zwei Personen aus der IT-Abteilung. Sie betreiben die Azure-Umgebung. Sie erstellen und verwalten die Ressourcen in den Ressourcengruppen, zum Beispiel Netzwerk, Server und Storage.

- **Contributor in Test und Produktiv:** Sie können Ressourcen erstellen, ändern und löschen. Sie können aber keine Rechte an andere Personen geben. In Produktiv schützt ein Lock vor dem Löschen. Den Lock kann nur der Owner entfernen.
- **Storage Blob Data Contributor:** Sie laden die Kursmaterialien hoch und können sie lesen.
- **Warum nicht Owner:** Owner kann Rechte vergeben. Das brauchen sie im Alltag nicht.

Owner der Subscription ist nur eine Person: der Administrator. Er erstellt mit Bicep die Grundlage: die Ressourcengruppen, die Policies, den Lock und die Rechte. Das kann ein Contributor nicht. In diesem Projekt bin das ich. Ich mache hier auch die Arbeit der IT-Admins.

## Namenskonvention und Tags

### Namen

Muster:

`<typ>-<projekt>-[rolle]-<umgebung>-<region>-<nn>`

| Teil | Bedeutung | Werte |
|---|---|---|
| typ | Abkürzung für den Ressourcentyp | rg, vnet, snet, nsg, vm, pip, ng, st |
| projekt | Abkürzung für den Namen der Firma | mblick |
| rolle | Aufgabe der Ressource. Nur wenn es zwei Ressourcen vom gleichen Typ gibt | web, intern, nat |
| umgebung | die Umgebung | test, prod |
| region | Azure-Region Germany West Central | gwc |
| nn | Nummer, wenn es mehrere gibt | 01, 02, 03 |

Beispiele für die Testumgebung:

| Ressource | Name |
|---|---|
| Ressourcengruppe | rg-mblick-test-gwc-01 |
| VNet | vnet-mblick-test-gwc-01 |
| Subnetz (web) | snet-mblick-web-test-gwc-01 |
| NSG (web) | nsg-mblick-web-test-gwc-01 |
| VM (web) | vm-mblick-web-test-gwc-01 |
| Public IP (web) | pip-mblick-web-test-gwc-01 |
| NAT Gateway | ng-mblick-test-gwc-01 |
| Storage Account | stmblicktestgwc01 |

Ausnahme Storage Account:

Der Name vom Storage Account darf nur Kleinbuchstaben und Zahlen haben, keinen Bindestrich. Er hat höchstens 24 Zeichen und muss weltweit eindeutig sein. Deshalb schreibe ich die Teile ohne Bindestrich: `st<projekt><umgebung><region><nn>`. Wenn der Name schon vergeben ist, nehme ich die nächste Nummer.

Windows-VM:

Der Computername in Windows hat höchstens 15 Zeichen. Deshalb bekommt die Windows-VM in Windows einen kürzeren Namen.

Sprache der Namen:

Die Namen von Skripten, Bicep-Dateien und Parametern sind auf Englisch. Die Namen von Ordnern und Dokumenten sind auf Deutsch.

### Tags

Jede Ressource bekommt diese Tags:

| Tag | Beispiel | Wofür |
|---|---|---|
| Umgebung | test, prod | Zeigt, ob die Ressource zu Test oder Produktiv gehört. |
| Projekt | mblick-azure | Zeigt, zu welchem Projekt die Ressource gehört. So sehe ich die Kosten vom Projekt. |
| Abteilung | IT | Zeigt, welche Abteilung die Kosten bezahlt. |
| Verantwortlich | IT-Admins | Zeigt, wer sich um die Ressource kümmert. Das ist eine Rolle, kein Name von einer Person. |

### Region

Die Azure-Region ist Germany West Central (Frankfurt). Die Firma und ihre Kunden sind in Deutschland. So bleiben die Daten in Deutschland und die Latenz ist niedrig.

## Umgebungen

Es gibt zwei Umgebungen: Test und Produktiv. Beide werden mit den gleichen Bicep-Dateien gebaut. Jede Umgebung hat eine eigene Parameterdatei (`test.bicepparam` und `prod.bicepparam`). Dort stehen die Werte, die anders sind.

Zuerst baue ich die Testumgebung. Wenn dort alles funktioniert, baue ich am Ende die Produktivumgebung mit den gleichen Dateien.

| | Test | Produktiv |
|---|---|---|
| Namen | mit `test` | mit `prod` |
| Tag Umgebung | test | prod |
| Adressraum | siehe Adressplan | siehe Adressplan |
| Resource Lock | nein | ja, schützt vor dem Löschen |
| Daten | nur Testdaten | echte Daten |

## Adressplan

| Umgebung | VNet | Subnetz web | Subnetz intern |
|---|---|---|---|
| Test | 10.10.0.0/16 | 10.10.1.0/24 | 10.10.2.0/24 |
| Produktiv | 10.20.0.0/16 | 10.20.1.0/24 | 10.20.2.0/24 |
| Reserve (für ein zweites VNet) | 10.30.0.0/16 | | |

Nutzbare Adressen pro Subnetz:

Von den insgesamt 256 Adressen sind 251 pro Subnetz verfügbar.
- 1 ist für die Broadcastadresse
- 1 für die Netzwerkadresse
- 3 werden von Azure selbst für Azure DNS und das Standardgateway verwendet

Warum diese Adressen:

- Sie sind einfach zu lesen: Die zweite Zahl zeigt die Umgebung (10 = Test, 20 = Produktiv), die dritte Zahl zeigt das Subnetz.
- Die drei Adressräume überschneiden sich nicht. Das ist wichtig, wenn man die VNets später verbinden will.
- Private Adressen kosten nichts. Deshalb sind die Adressräume groß. Einen Adressraum später zu vergrößern ist schwierig.

## Architektur

![Architektur](bilder/architektur.png)

Das Bild zeigt die zwei Umgebungen. Test und Produktiv haben den gleichen Aufbau: ein VNet mit zwei Subnetzen, zwei VMs, ein NAT Gateway und einen Storage Account.

Aus dem Internet ist nur der Webserver erreichbar. Der interne Server hat keine öffentliche IP-Adresse. Er ist nur vom Webserver über Port 80 erreichbar.

Der interne Server kommt über das NAT Gateway ins Internet, aber nur ausgehend. Von außen kommt niemand zum internen Server.

## NSG-Regeln

Eingehende Regeln für die Testumgebung:

**NSG web**

| Quelle | Ziel | Port | Aktion | Begründung |
|---|---|---|---|---|
| Internet | Subnetz web | 80 | Erlauben | Die Webseite muss für alle im Internet erreichbar sein. Im Projekt Port 80 (HTTP); in echt wäre es Port 443 (HTTPS) mit Zertifikat. |
| IP-Adresse der IT-Admins | Subnetz web | 22 | Erlauben | Nur die IT-Admins dürfen den Webserver mit SSH verwalten. Im Projekt ist das meine IP-Adresse. |

**NSG intern**

| Quelle | Ziel | Port | Aktion | Begründung |
|---|---|---|---|---|
| Subnetz web | Subnetz intern | 80 | Erlauben | Die Webseite holt die Kursdaten vom internen Server. |
| VNet (alles andere) | Subnetz intern | alle | Verweigern | Der interne Server soll nur vom Webserver erreichbar sein, und nur über Port 80. |


## Kostenschätzung

Die Tabelle zeigt die geschätzten Kosten für eine Umgebung im Dauerbetrieb, also 730 Stunden pro Monat. Die Preise kommen aus dem Azure-Preisrechner (Dezember 2026, nutzungsbasierte Bezahlung, Region Germany West Central).

| Ressource | Annahme | Kosten pro Monat |
|---|---|---|
| Linux-VM (web) | D2ads v6, 2 vCPU, 8 GB RAM | 91,83 € |
| Windows-VM (intern) | D2ads v6, mit Windows-Lizenz | 153,05 € |
| 2 Disks | Standard SSD, 32 GB | 4,74 € |
| 2 Public IPs | Standard, statisch | 6,65 € |
| NAT Gateway | 10 GB Daten | 30,35 € |
| Storage Account | 50 GB, LRS, Hot | 1,92 € |
| Backup | nur die Windows-VM, LRS | 5,74 € |
| **Summe** | | **294,28 €** |

Am teuersten sind die zwei VMs. Die Windows-VM kostet mehr, weil die Lizenz im Preis enthalten ist. In meiner Subscription war die günstigere B-Serie nicht verfügbar. Deshalb habe ich die kleinste Größe aus der D-Serie genommen.

Im Projekt laufen die VMs und das NAT Gateway nur während der Tests. Danach lösche ich sie. Die echten Kosten vom Projekt stehen am Ende in der README.