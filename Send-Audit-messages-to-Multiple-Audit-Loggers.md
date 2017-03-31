## Overview

This feature allows the user to configure multiple Audit Record Repositories in the archive device which facilitates to send out audit messages to different loggers at the same time.

## Configuration

You will first need to do the basic configuration for audit logging as explained [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Messages-for-different-DICOM-and-proprietary-services). To configure more than one Audit Record repository, you may

 - create a LDIF file (e.g.):

        dn: cn=Audit Logger1,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmAuditSourceTypeCode: 4
        dcmAuditRecordRepositoryDeviceReference: dicomDeviceName=logstash1,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmAuditLogger
        dicomNetworkConnectionReference: cn=syslog,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmAuditMessageSchemaURI: http://www.dcm4che.org/DICOM/audit-message.rnc
        cn: Audit Logger1
        -

        dn: dicomDeviceName=logstash1,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmDevice
        objectClass: dicomDevice
        dicomDeviceName: logstash1
        dicomInstalled: TRUE
        dicomPrimaryDeviceType: LOG

        dn: cn=syslog,dicomDeviceName=logstash1,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmNetworkConnection
        objectClass: dicomNetworkConnection
        dicomHostname: localhost1
        cn: syslog
        dcmProtocol: SYSLOG_UDP
        dicomPort: 514

        dn: cn=Audit Record Repository,dicomDeviceName=logstash1,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmAuditRecordRepository
        cn: Audit Record Repository
        dicomNetworkConnectionReference: cn=syslog,dicomDeviceName=logstash1,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        -

 - and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/device.html#id1), [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1), [Audit Logger](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/auditLogger.html#id1) and [Network Connection](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html#id1) to understand the description of attributes.

Note that above configuration shows entries for second audit record repository to be added to the archive in addition to the first one explained [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Messages-for-different-DICOM-and-proprietary-services). You may add as many number of audit record repositories as required by your application in above configuration and import them at once in LDAP. Ensure that each of the audit record repository is configured as a device as explained [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Messages-for-different-DICOM-and-proprietary-services#logstash) and it should be referenced in the `dcm4chee-arc` device as explained [here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Messages-for-different-DICOM-and-proprietary-services/_edit#audit-logger-reference-in-archive-device)