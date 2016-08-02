###Overview
DCM4CHEE Archive, if configured for this feature, implements the auto forwarding of incoming HL7 messages to other HL7 receiving systems. This can be used in the cases when some HL7 sender is configured or has the ability to send HL7 messages only to one system (in this case DCM4CHEE Archive), then DCM4CHEE Archive can forward to same to multiple other systems who need these HL7 messages.

###Configuration

The below explained points can be done on archive device level or hl7 application extension level depending upon your application and use case.

Add a new hl7ForwardRule, explained as follows :

1. Right click on dicomDeviceName=dcm4chee-arc and select New -> New Entry

2. Next select Create entry from scratch and click Next

3. In Available object classes, select hl7ForwardRule and click Add. This will now be reflected in Selected object classes, then click Next

4. In the RDN dropdown select cn. In the text field beside it enter the common name for this entry. In our example we set it to Forward HL7 and click Next.

5. hl7ApplicationName may contain more than one destination names. We set it to HL7RCV|DCM4CHEE as it is the hl7ApplicationName of hl7rcv (which is one of the dcm4che tools) is configured in the sample-config.ldif file

6. You can now go to this newly created rule in your archive device and add property (using Ctrl+Shift++) dcmProperty. This specifies the condition which need to match in order to use this feature. For eg, we set it to MSH-9=ADT^A28^ADT_A05. This can take values as any of the message header elements as indicated in the example. It could also take values as below :
````
SendingHostName[!]=<regex> 
SendingApplicationEntityTitle[!]=<regex> 
ReceivingingApplicationEntityTitle[!]=<regex> 
````
Note : The ! given in [] means that one may even specify a ‘not equal to’ in the condition. <regex> is the 	value of host name or application entity title.

You may add more than one dcmProperty as per your use case and application. You can now see the changes in the Modification Logs section (bottom centre of the LDAP browser) as shown below

````
dn: cn=Forward HL7,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM 	Configuration,dc=dcm4che,dc=org
changetype: add
objectClass: hl7ForwardRule
objectClass: top
hl7FwdApplicationName: HL7RCV|DCM4CHEE
cn: Forward HL7
changetype: modify
replace: dcmProperty
dcmProperty: MSH-9=ADT^A28^ADT_A05
````