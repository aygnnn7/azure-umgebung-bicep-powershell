## Szenario

Die Sprachhaus Mainblick GmbH ist eine fiktive Sprachschule in Frankfurt am Main. Sie bietet Deutsch- und Englischkurse für Erwachsene an. Die Firma hat ungefähr 30 Mitarbeiter in drei Abteilungen: Unterricht, Verwaltung und IT.

Bis jetzt laufen die Webseite und das Programm für die Kursverwaltung auf eigenen Servern im Büro. Das Programm für die Kursverwaltung kommt von einer externen Firma. Die Sprachschule will diese Server jetzt in die Cloud bringen und hat Azure gewählt.

In Azure braucht die Sprachschule:
- eine öffentliche Webseite,
- einen internen Server für die Kursverwaltung,
- einen Speicher für Kursmaterialien,
- eine Testumgebung für neue Versionen.

Die Sprachschule will ihre eigenen Programme weiter nutzen und die Server selbst verwalten. Deshalb nutzt sie virtuelle Maschinen (IaaS) und keine fertige Software.

Nicht Teil des Projekts sind: mehrere Standorte, mehrere Subscriptions und eine Verbindung zum alten Büro-Netzwerk (VPN).

## Zugriffsmatrix

| Gruppe | Test-Ressourcengruppe | Produktiv-Ressourcengruppe | Storage Account (Daten) |
|---|---|---|---|
| Leitung | Reader | Reader | kein Zugriff |
| Dienstleister | Contributor | kein Zugriff | kein Zugriff |
| IT-Admins | Contributor | Contributor | Storage Blob Data Contributor |

### Gruppen und Begründung

**Leitung:** Die Schulleiterin und eine Person aus der Buchhaltung. Sie wollen sehen, was in Azure läuft und wie viel es kostet. Sie ändern nichts.

- **Reader in Test und Produktiv:** Sie müssen nur sehen, nicht ändern. So können sie auch nichts aus Versehen löschen.
- **Kein Zugriff auf den Storage:** Die Kursmaterialien brauchen sie für ihre Arbeit nicht.

**Dienstleister:** Zwei Personen von der externen Firma, die das Programm für die Kursverwaltung macht. Sie installieren neue Versionen in der Testumgebung und testen sie dort.

- **Contributor in Test:** Sie können in der Testumgebung Ressourcen hinzufügen, ändern und löschen, aber nur dort.
- **Kein Zugriff auf Produktiv und Storage:** Sie sind nicht von der Sprachschule. Sie brauchen für ihre Arbeit nur die Testumgebung.

**IT-Admins:** Zwei Personen aus der IT-Abteilung. Sie bauen und betreiben die Azure-Umgebung.

- **Contributor in Test und Produktiv:** Sie können alle Ressourcen erstellen, ändern und löschen. Sie können aber keine Rechte an andere Personen geben.
- **Storage Blob Data Contributor:** Sie laden die Kursmaterialien hoch und können sie lesen.
- **Warum nicht Owner:** Owner kann Rechte vergeben. Das brauchen sie im Alltag nicht. 

Owner der Subscription ist nur eine Person: der Administrator, der die Umgebung mit Bicep aufbaut und die Rechte vergibt. In diesem Projekt bin das ich.