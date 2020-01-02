This page briefly describes the tests how one can use C-MOVE and C-STORE SCP provided by **external AE different from 
that of** C-FIND **external AE**.

## Configuration

Configure [Remote Application Entity](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities) 
for an external archive providing C-FIND SCP. Configure a second 
[Remote Application Entities](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Remote-Application-Entities) for an 
external archive providing C-MOVE SCP and/or an external archive capable of receiving rejection notes acting as C-STORE SCP. 

### Using Archive UI

- Add a Web Application for external archive providing C-FIND SCP : 
Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension -> Child Objects -> Web Application 
-> Add new Web Application`. Specify 
   - `Web Application name`
   - `Web Service Path` : `/dcm4chee-arc/aets/DCM4CHEE/dimse/DCM4CHEE_CLONE` (Replace `DCM4CHEE` and `DCM4CHEE_CLONE` by AE of 
   your internal (if renamed) and first external archive respectively) 
   - `Web Service Classes` : `QIDO_RS` and `QIDO_COUNT`.
   - `AE Title` : `DCM4CHEE` (Replace `DCM4CHEE` by AE of your internal archive, if changed) and `Save`.
- Add a Web Application for external archive providing C-MOVE SCP or C-STORE SCP : 
Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension -> Child Objects -> Web Application 
-> Add new Web Application`. Specify 
   - `Web Application name`
   - `Web Service Path` : `/dcm4chee-arc/aets/DCM4CHEE/dimse/DCM4CHEE_CLONE2/query:DCM4CHEE_CLONE` 
   (Replace `DCM4CHEE`, `DCM4CHEE_CLONE` (C-FIND SCP) and `DCM4CHEE_CLONE2` (C-MOVE SCP and/or C-STORE SCP), as per your 
   configurations.) 
   - `Web Service Classes` : `MOVE_MATCHING` and `REJECT`.
   - `AE Title` : `DCM4CHEE` (Replace `DCM4CHEE` by AE of your internal archive, if changed) and `Save`.
- (OPTIONAL) Add a Web Application for second external archive (if it also provides C-FIND SCP) : 
Go to `Configuration page -> Devices tab -> dcm4chee-arc -> Device Extension -> Child Objects -> Web Application 
-> Add new Web Application`. Specify 
   - `Web Application name`
   - `Web Service Path` : `/dcm4chee-arc/aets/DCM4CHEE/dimse/DCM4CHEE_CLONE2` (Replace `DCM4CHEE` and `DCM4CHEE_CLONE2` by AE of 
   your internal (if renamed) and second external archive respectively) 
   - `Web Service Classes` : `QIDO_RS` and `QIDO_COUNT`.
   - `AE Title` : `DCM4CHEE` (Replace `DCM4CHEE` by AE of your internal archive, if changed) and `Save`.

### Using LDAP

One may either
- create a LDIF file (e.g.):
    
        version: 1
        
        dn: dcmWebAppName=DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmWebServiceClass: QIDO_RS
        dcmWebServiceClass: QIDO_COUNT
        objectClass: dcmWebApp
        dicomAETitle: DCM4CHEE
        dcmWebAppName: DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE
        dcmWebServicePath: /dcm4chee-arc/aets/DCM4CHEE/dimse/DCM4CHEE_CLONE

        dn: dcmWebAppName=DCM4CHEE-EXT-MOVE-REJECT,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmWebServiceClass: MOVE_MATCHING
        dcmWebServiceClass: REJECT
        objectClass: dcmWebApp
        dicomAETitle: DCM4CHEE
        dcmWebAppName: DCM4CHEE-EXT-MOVE-REJECT
        dcmWebServicePath: /dcm4chee-arc/aets/DCM4CHEE/dimse/DCM4CHEE_CLONE2/query:DCM4CHEE_CLONE

        dn: dcmWebAppName=DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE2,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        dcmWebServiceClass: QIDO_RS
        dcmWebServiceClass: QIDO_COUNT
        objectClass: dcmWebApp
        dicomAETitle: DCM4CHEE
        dcmWebAppName: DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE
        dcmWebServicePath: /dcm4chee-arc/aets/DCM4CHEE/dimse/DCM4CHEE_CLONE2


   and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) 
to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc2`) in the Archive Configuration. 

Refer to [Web Application](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#id1)   
to understand the description of attributes.
        
Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Tests

- Go to `Navigation page -> Studies tab`, select `DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE` from `Web App Service` dropdown and proceed with : 
    - `SUBMIT` : To see list of studies on first external archive.
    - `COUNT` : To see count of studies on first external archive.
- (OPTIONAL) Go to `Navigation page -> Studies tab`, select `DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE2` from `Web App Service` dropdown and proceed with : 
    - `SUBMIT` : To see list of studies on second external archive.
    - `COUNT` : To see count of studies on second external archive.
- For use cases, where one wants to reject study/series/instance only from second external archive, which are also available 
on first external archive, select again `DCM4CHEE-EXT-QIDO-DCM4CHEE_CLONE` from `Web App Service` dropdown and `SUBMIT` and : 
    - On any of the Study from the list :
        - `Show Series` : To see series of study on first external archive.
        - `Reject Study` : Study will be rejected from second external archive.
    - On any of the Series of the Study from the list :
        - `Show Instances` : To see instances of series in external archive.
        - `Reject Series` : Series of the study will be rejected from second external archive.
    - On any of the Instances of Series from the list :
        - `Reject Instance` : Instance of the series will be rejected from second external archive.        
    - From `More functions` dropdown :
        - `Retrieve Matching Studies` : [Currently unavailable](https://github.com/dcm4che/dcm4chee-arc-light/issues/2336)        