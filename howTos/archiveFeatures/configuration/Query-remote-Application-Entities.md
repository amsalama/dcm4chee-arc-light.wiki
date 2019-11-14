In order to enable the UI to dispatch queries to External AETs it is necessary that:

1. A http/https connection is defined in the related device - see: [Network Connection](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html).
2. A web-application definition providing the the QIDO-RS service class is defined, referencing the AET, the above connection and providing path for the QIDO request - see: [Web Application](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html)

Such a web application then can be selected and used for queries from the UI.

In case the target AET does not provide QIDO-RS, it is possible to mock up QIDO-RS for the AET by associating the web-app with the FIND-RS service endpoint of the dcm4chee archive instead - see: [FIND-RS](http://petstore.swagger.io/index.html?url=http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/FIND-RS). In such a case, the QIDO requests from the UI will be interpreted as FIND-RS requests by the dcm4chee archive, being dispatched via DICOM C-FIND queries from the dcm4chee archive towards the EXT_AET.

We will present two examples the two above situations:

1. The AET `EXT_AET` provides QIDO-RS on `http://ext.aet.host:80/QIDO_Path`
2. The AET `EXT_AET` does not provide QIDO-RS. In this case, we assume the dcm4chee archive RS services are accessible from the UI via `http://dcm4chee.arc.host:8080`. We further assume that a `DCM4CHEE` Archive AET is defined within the dcm4chee archive and shall be used as Calling AET in the resulting C-FIND requests to EXT_AET.

In both cases, we assume `ext_aet` as device name for the External AET.

## The AET `EXT_AET` provides QIDO-RS

1. Create related Network Connection
```
dn: cn=http,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmNetworkConnection
objectClass: dicomNetworkConnection
dicomHostname: ext.aet.host
cn: http
dcmProtocol: HTTP
dicomPort: 80
```
2. Create QIDO-RS Web Application
```
dn: dcmWebAppName=EXT_AET,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmWebApp
dcmWebAppName: EXT_AET
dcmWebServiceClass: QIDO_RS
dcmWebServicePath: /QIDO_Path
dicomNetworkConnectionReference: cn=http,dicomDeviceName= ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
dicomDescription: QIDO-RS Web Application for EXT_AET
dicomAETitle: EXT_AET
```

## The AET `EXT_AET` does not provide QIDO-RS

1. Create related Network Connection - pointing, as mentioned before, to the dcm4chee archive RS port
```
dn: cn=http,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmNetworkConnection
objectClass: dicomNetworkConnection
dicomHostname: dcm4chee.arc.host
cn: http
dcmProtocol: HTTP
dicomPort: 8080
```
2. Create QIDO-RS Web Application - pointing towards the FIND-RS endpoint of the dcm4chee archive
```
dn: dcmWebAppName=EXT_AET,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmWebApp
dcmWebAppName: EXT_AET
dcmWebServiceClass: QIDO_RS
dcmWebServicePath: /dcm4chee-arc/aets/DCM4CHEE/dimse/EXT_AET
dicomNetworkConnectionReference: cn=http,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
dicomAETitle: EXT_AET
dicomDescription: QIDO-RS Web Application for EXT_AET
```

In both cases, after reloading the configuration, you shall be able to select the newly created Web Application in the UI and execute queries. 

