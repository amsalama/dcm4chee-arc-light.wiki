In order to enable the UI to perform queries to an [External AET](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dicomaetitle) it is necessary that a [Web Application](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html) providing the the QIDO-RS [Service Class](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dcmwebserviceclass) is defined, referencing the external [AET](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dicomaetitle), the above [Connection](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dicomnetworkconnectionreference) and providing [Path](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dcmwebservicepath) to a QIDO service endpoint.

Such a web application then can be selected and used for queries from the UI. There are two options:

1. The target [AET](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dicomaetitle) supports QIDO-RS
2. The target [AET](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html#dicomaetitle) does not support QIDO-RS, but supports DICOM C-FIND 

In both cases, we expect that the target AET has already been defined in the config i.e.:
```
dicomDeviceName=ext_aet
... cn=dicom,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
... dicomAETitle=EXT_AET,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
```

## Target AET Supports QIDO-RS

We further expect, that `EXT_AET`'s QIDO-RS endpoint is `ext.aet.host:80/qido`. These are the steps to take:

1. Create a http Network Connection pointing at the QIDO endpoint
```
dn: cn=http,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmNetworkConnection
objectClass: dicomNetworkConnection
dicomHostname: ext.aet.host
cn: http
dcmProtocol: HTTP
dicomPort: 80
```
2. Create a Web Application associated with the network connection implementing the QIDO-RS Web Service Class
```
dn: dcmWebAppName=EXT_AET,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmWebApp
dcmWebAppName: EXT_AET
dcmWebServiceClass: QIDO_RS
dcmWebServicePath: /qido/path
dicomNetworkConnectionReference: cn=http,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
dicomDescription: QIDO-RS Web Application for EXT_AET
dicomAETitle: EXT_AET
```

## Target AET Does Not Support QIDO-RS but Supports DICOM C-FIND

In this case, there is no QIDO-RS endpoint available for the `EXT_AET`. Instead, the related QIDO queries will be directed towards the [FIND-RS](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/FIND-RS) endpoint of the dcm4chee archive to achieve. The [FIND-RS](http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/FIND-RS) service will then take care of:

1. Translating the QIDO requests to DICOM C-FIND queries to `EXT_AET`
2. Translating the C-FIND responses provided by `EXT_AET` back to to QIDO compatible responses that can be interpreted by the UI 
 
We further expect that the dcm4chee archive's main AET is `DCM4CHEE`. 

The target Web Application, associated with the FIND-RS endpoint of the dcm4chee archive, shall be defined as

```
dn: dcmWebAppName=EXT_AET,dicomDeviceName=ext_aet,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
objectClass: dcmWebApp
dcmWebAppName: EXT_AET
dcmWebServiceClass: QIDO_RS
dcmWebServicePath: /dcm4chee-arc/aets/DCM4CHEE/dimse/EXT_AET
dicomAETitle: EXT_AET
dicomDescription: QIDO-RS Web Application for EXT_AET
```

Note that the `dcmWebServicePath` coresponds to `/dcm4chee-arc/aets/{dcm4chee archive AET}/dimse/{external AET}`. Also note, that there is no associated network connection. Due to https://github.com/dcm4che/dcm4chee-arc-light/issues/2263, in such a case, the missing connection is supplemented from the current UI Web Application connection. 

In both cases, after reloading the configuration, you shall be able to select the newly created Web Application in the UI and execute queries.

The next related steps are:
* [Retrieve from remote Application Entities](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Retrieve-from-remote-Application-Entities)
* [Display Images from remote Application Entities using WADO](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Display-Images-from-remote-Application-Entities-using-Wado)



