## Overview

Enabling emission of audit messages for different DICOM and proprietary services enables the user to keep track of the different events in which the archive is involved. Refer [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Supported-Audit-Messages-and-Events) for a complete list of audit messages which are emitted by the archive.

## Configuration

Note that default-config.ldif and sample-config.ldif already have the below configurations.

### Archive

You may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmAuditPollingInterval
        dcmAuditPollingInterval: PT5M
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmAuditAggregateDuration
        dcmAuditAggregateDuration: PT1M
        -

        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmAuditSpoolDirectory
        dcmAuditSpoolDirectory: ${jboss.server.data.dir}/audit-spool
        -

        dn: cn=Audit Logger,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmAuditSourceTypeCode: 4
        dcmAuditRecordRepositoryDeviceReference: dicomDeviceName=logstash,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmAuditLogger
        dicomNetworkConnectionReference: cn=syslog,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmAuditMessageSchemaURI: http://www.dcm4che.org/DICOM/audit-message.rnc
        cn: Audit Logger
        -

        dn: cn=syslog,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dicomHostname: localhost
        objectClass: dicomNetworkConnection
        objectClass: dcmNetworkConnection
        dcmProtocol: SYSLOG_UDP
        dcmClientBindAddress: 0.0.0.0
        cn: syslog
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1), [Audit Logger](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/auditLogger.html#id1) and [Network Connection](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html#id1) to understand the description of attributes.

Refer [ISO-8601 Duration format](https://en.wikipedia.org/wiki/ISO_8601#Durations) for more know-how on Durations.

### Logstash

You may 
 - create a LDIF file (e.g.):

        version: 1

        dn: dicomDeviceName=logstash,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmDevice
        objectClass: dicomDevice
        dicomDeviceName: logstash
        dicomInstalled: TRUE
        dicomPrimaryDeviceType: LOG

        dn: cn=syslog,dicomDeviceName=logstash,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmNetworkConnection
        objectClass: dicomNetworkConnection
        dicomHostname: localhost
        cn: syslog
        dcmProtocol: SYSLOG_UDP
        dicomPort: 514

        dn: cn=Audit Record Repository,dicomDeviceName=logstash,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmAuditRecordRepository
        cn: Audit Record Repository
        dicomNetworkConnectionReference: cn=syslog,dicomDeviceName=logstash,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        -

 - and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/device.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

## Testing 

We shall test audit message for one of the events. 

1. Query studies from archive UI. In your `$WILDFLY_HOME/standalone/data/audit-spool/Audit_Logger` location you will find the corresponding spool file ready for audit.

2. Start the syslogd tool 

        syslogd --udp -b 514

3. After the audit polling interval is reached you will find the corresponding audit message sent out in an xml file in the location from where you started the syslogd tool. Sample [audit message](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/data/syslog6034198682365500431.xml) for query studies.