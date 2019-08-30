
## Brief Description

This feature can be enabled for the case wherein DCM4CHEE archive acts as a long term archive and there also 
exists a 'Leading' archive which receives the regular DICOM/HL7 updates but doesn't forward the same to the long term archive.
By enabling this feature, when the workstation/viewers query DCM4CHEE long term archive they will receive updated 
attributes of patient/study objects.

## Configuration

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Extensions` and  
`Edit extension` of `Archive Device`.
2. In the `Attributes` section, add C-FIND SCP AE Title for `Spanning C-Find SCP` field. As per one's requirement, select 
`Spanning C-Find SCP Policy`. If needed, select `Spanning C-Find SCP Retrieve AE Title` and `Save`.
3. Also it is advisable to set value for the field `Query Max Number Of Results` to avoid `OutOfMemoryErrors` which may 
occur for unlimited C-FIND requests.

### Using LDAP

One may either
- create a LDIF file (e.g.):


        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmSpanningCFindSCP
        dcmSpanningCFindSCP: LEADING_C_FIND_SCP
        -
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmSpanningCFindSCPPolicy
        dcmSpanningCFindSCPPolicy: MERGE
        -
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmQueryMaxNumberOfResults
        dcmQueryMaxNumberOfResults: 100
        -

   and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Device Level (e.g.: `dicomDeviceName=dcm4chee-arc`) of the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
and [Archive Attribute Coercion](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveAttributeCoercion.html#id1) 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

### Using dcm4che tool

#### Required dcm4che Tool

- [findscu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-findscu/README.md) implements a 
  C-FIND SCU.

#### Steps

- Ensure the study or patient is available on your archive as well as on archive which acts as a Leading Archive.
- Ensure one (or more) attribute(s) have different values on the two archives.
- Use findscu to get the result from Leading Archive. (In below example, we assume `PatientName` is different on two archives 
and want to receive correct `PatientName` from Leading Archive)
    
    
    findscu -c DCM4CHEE@localhost:11112 -r PatientName

### Using Archive UI

- Ensure the study or patient is available on your archive as well as on archive which acts as a Leading Archive.
- Ensure one (or more) attribute(s) have different values on the two archives.
- On Studies page, select `External AET`, then select your archive AET from dropdown and do a Study/Patient query to see 
the result shows attribute(s) from the Leading Archive.