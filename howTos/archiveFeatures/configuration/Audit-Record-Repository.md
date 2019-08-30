## Overview

This page explains how one can add an Audit Record Repository, to make use of [Audit logging](https://github.com/dcm4che/dcm4chee-arc-light/wiki/HowTos#audit-logging) 
features.

## Configuration

### Using Archive UI

1. Go to `Menu -> Configuration`, then on `Devices` page. From `More functions` dropdown select `Create device`.
Enter value in `Device Name` field and `Save`.
2. Go to `Child Objects` and `+ Add` a `Network Connection`. Enter values in fields `Name`, `Hostname`, `Port` and `Save`.
3. Next go to its `Extensions`, then select `+` for adding `Network Connection Extension` to append proprietary dcm4che 
attributes. Select `SYSLOG_TLS` or `SYSLOG_UDP` from `Protocol` dropdown and `Save`.
5. Next go to the `Extensions` of the newly created device and `Edit extension` of `Device extension`. Again go to its 
`Extensions` and select `+` for adding `Audit Record Repository`. Select the connection for `Network Connection Reference` 
field and `Save`.

### Using LDAP

One may either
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

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.
    
One may refer [Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/device.html#id1), 
[Network Connection](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html#id1),
[dcm4che Network Connection](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/dcmNetworkConnection.html#id1) and
[Audit Record Repository](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/auditRecordRepository.html#id1) to understand the description of attributes.

Ensure that after creation of an Audit Record Repository as explained above, 
[Audit logger](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Audit-Logger) is configured as well.

Go to the Control tab on Configuration page in archive UI and reload the configuration.