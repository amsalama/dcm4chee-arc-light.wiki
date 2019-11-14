In order to enable the UI to dispatch queries to External AETs it is necessary that:

1. a http/https connection is defined in the related device
2. a web-application definition providing the the @QIDO-RS@ service class is defined, referencing the AET, the above connection and providing path for the QIDO request

Such a web application then can be selected and used for queries from the UI.

In case the target AET does not provide QIDO-RS, it is possible to mock up QIDO-RS for the AET by associating the web-app with the @FIND-RS@ service endpoint of the dcm4chee archive instead (see: http://petstore.swagger.io/index.html?url=http://petstore.swagger.io/index.html?url=https://raw.githubusercontent.com/dcm4che/dcm4chee-arc-light/master/dcm4chee-arc-ui2/src/swagger/openapi.json#/FIND-RS). 

These are the steps to take:

1. Add http/https network connection to the AET
```





# the AET supports DICOM QIDO
# to translate the QIDO queries from the UI to requests to a DIMSE/cfindscp requests on the archive backend. The way to do so is to

# Add http and https connection connection the 