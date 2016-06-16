## Configuration

To configure logging of received HL7 messages, one has to add below attributes on device / HL7 application extension level. If the attributes are absent, then there is no logging of received HL7 messages.

````
dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: hl7LogFilePattern
hl7LogFilePattern: ${jboss.server.data.dir}/hl7/${date,yyyy/MM/dd}/${SerialNo}-${MSH-9}.hl7

dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: add
add: hl7ErrorLogFilePattern
hl7ErrorLogFilePattern: ${jboss.server.data.dir}/hl7-error/${date,yyyy/MM/dd}/${SerialNo}-${MSH-9}.hl7
````

The received HL7 messages are logged as it is to the file pattern as mentioned in above attributes. In case of any error, it would be logged to pattern provided by _hl7ErrorLogFilePattern_.

As shown in the above attributes, user can provide date format as per one's choice, HL7 message header field number and a SerialNo for uniqueness of file names.