A FHIR HL7 PDQ Service searches for patient demographics for patient(s) available on an external patient demographics 
supplier capable of responding to [(GET) FHIR HTTP requests](http://hl7.org/fhir/R4/http.html) addressing the 
[Patient Resource type](https://profiles.ihe.net/ITI/PDQm/ITI-78.html#2378412-message-semantics).

Example of FHIR Patient Demographics Supplier - [HAPI FHIR Server](https://github.com/smart-on-fhir/hapi)

## Configuration

### Device & Network Connection for external patient demographics supplier

- Create an own [device](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/device.html). 
  - Accessible from archive UI _Configuration_ page - _Devices_ tab - _More Functions_ dropdown - _Create Device_
- Create a [Network Connection](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html) 
  - Accessible from archive UI _Configuration_ page - _Devices_ tab - _Edit_ <your-fhir-device> eg. _test-hapi_ - _Child Objects_ - _Network Connections_
  - Reference [Protocol](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/dcmNetworkConnection.html#dcmprotocol) 
  as _HTTP_ in its [Network Connection Extension](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/dcmNetworkConnection.html) 

### Web Application for external patient demographics supplier

- Create a [[Web Application]] in the same device (created above) 
  - Accessible from archive UI _Configuration_ page - _Devices_ tab - _Edit_ <your-fhir-device> eg. _test-hapi_ - _Device Extension (Edit)_ - _Child Objects_ - _Web Applications_  
  - Select the above created network connection in _Web Application Network Connections_ 
  - Select _FHIR_ as the _Web Service Class_
  - Configure the relative resource path of external patient demographics supplier FHIR server in _Web Service Path_

### PDQ Service for external patient demographics supplier in archive device

- In archive device _dcm4chee-arc_, Create a [PDQ Service Descriptor](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/pdqService.html) 
  - Accessible from archive UI _Configuration_ page - _Devices_ tab - _Edit_ <your-archive-device> eg. _dcm4chee-arc_ - _Device Extension (Edit)_ - _Archive Device Extension (Edit)_ - _Child Objects_ - _PDQ Service_
  - Refer the above Web Application in [PDQ Service URI](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/pdqService.html#dcmuri) 
  as `pdq-fhir:<your-web-app-name>`
- Some mandatory [PDQ Service Property(s)](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/pdqService.html#dcmproperty) 
  shall be configured as indicated below
  ````
  dcmProperty: XSLStylesheetURI=${jboss.server.temp.url}/dcm4chee-arc/fhir-pat2dcm.xsl
  dcmProperty: search._format=xml
  dcmProperty: search.identifier.system=https://github.com/synthetichealth/synthea
  ````
  Note : `https://github.com/synthetichealth/synthea` is an example. Replace with System portion of [_identifier_ search parameter](https://profiles.ihe.net/ITI/PDQm/ITI-78.html#23784121-query-search-parameters)

Complete list of configurable PDQ service properties and their descriptions

**Property** | **Description**
--- | --- 
XSLStylesheetURI | Stylesheet used to transcode Patient information from received `HL7 FHIR R4 Patient Resource Bundle`,  `${jboss.server.temp.url}/dcm4chee-arc/fhir-pat2dcm.xsl` by default 
search._format | [`_format` search parameter](http://hl7.org/fhir/http.html#parameters) (`xml`, `text/xml`, `application/xml` or `application/fhir+xml)`. Alternatively a corresponding  Accept header parameter (header.Accept) may be specified to ensure that the response is encoded in XML.
search.identifier.system | System portion of [`identifier` search parameter](https://profiles.ihe.net/ITI/PDQm/ITI-78.html#23784121-query-search-parameters). Gets overwritten by `search.identifier.system.issuer.{issuer} ` and `search.identifier.system.type.{type}`. If not specified DICOM attribute  _Patient ID (0010,0020)_ with no system portion is passed as  `identifier` search parameter.
search.identifier.system.issuer.{issuer} | System portion of `identifier` search parameter for Patient IDs which _Issuer of Patient ID (0010,0021)_ = {issuer}.  Gets overwritten by `search.identifier.system.type.{type}`
search.identifier.system.type.ISO | Prefix (`urn:oid:`) for System portion of `identifier` search parameter derived from  _Universal Entity ID (0040,0032)_ of the item of the _Issuer of Patient ID Qualifiers Sequence (0010,0024)_ if _Universal Entity ID Type (0040,0033)_ = `ISO`.
search.identifier.system.type.UUID | Prefix (`urn:uuid:`) for System portion of `identifier` search parameter derived from  _Universal Entity ID (0040,0032)_ of the item of the _Issuer of Patient ID Qualifiers Sequence (0010,0024)_ if _Universal Entity ID Type (0040,0033)_ = `UUID`.
search.identifier.system.type.URI | Prefix (`NONE`) for System portion of `identifier` search parameter derived from  _Universal Entity ID (0040,0032)_ of the item of the _Issuer of Patient ID Qualifiers Sequence (0010,0024)_ if _Universal Entity ID Type (0040,0033)_ = `URI`.
search.identifier.system.type.{type} | Prefix for System portion of `identifier` search parameter derived from  _Universal Entity ID (0040,0032)_ of the item of the _Issuer of Patient ID Qualifiers Sequence (0010,0024)_ if _Universal Entity ID Type (0040,0033)_ = {type}.
header.Accept | Accept HTTP header (`text/xml`, `application/xml` or `application/fhir+xml`). Alternatively a corresponding `_format` search parameter (search._format) may be specified to ensure that the response is encoded in XML. May include [FHIR Version Parameter](http://hl7.org/fhir/R4/http.html#version-parameter) `;   fhirVersion=4.0`.
header.{name} | any other HTTP header included in the request
search.{name} | any other search parameter included in the request

Alternatively, same steps indicated above can be directly imported into LDAP using following ldif

        version: 1       
        dn: dcmPDQServiceID=testHAPI,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmPDQService
        dcmPDQServiceID: testHAPI
        dcmURI: pdq-fhir:HAPI
        dicomDescription: Test PDQ with FHIR HL7 External Patient Demographics Supplier - HAPI Server
        dcmProperty: XSLStylesheetURI=${jboss.server.temp.url}/dcm4chee-arc/fhir-pat2dcm.xsl
        dcmProperty: search._format=xml
        dcmProperty: search.identifier.system=https://github.com/synthetichealth/synthea

        dn: dicomDeviceName=hapi-server,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmDevice
        objectClass: dicomDevice
        dicomDeviceName: hapi-server
        dicomInstalled: TRUE
        
        dn: cn=http,dicomDeviceName=hapi-server,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmNetworkConnection
        objectClass: dicomNetworkConnection
        dicomHostname: localhost
        cn: http
        dcmProtocol: HTTP
        dicomPort: 8780
        
        dn: dcmWebAppName=HAPI,dicomDeviceName=hapi-server,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmWebApp
        dcmWebAppName: HAPI
        dcmWebServiceClass: FHIR
        dcmWebServicePath: /hapi-fhir-jpaserver/fhir/Patient
        dicomNetworkConnectionReference: cn=http,dicomDeviceName=hapi-server,cn=Devi
        ces,cn=DICOM Configuration,dc=dcm4che,dc=org

with help of [Apache Directory Studio](https://directory.apache.org/studio/) or [LDAP Command Line Tools](https://ldap.com/ldap-tools/)

For the configuration to be effective - if configured using ldif snippet - use archive UI to reload the configuration.
- Accessible from _Configuration_ page - _Control_ tab

## References

### DICOM Conformance Statement
- [Device](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/device.html)
- [Network Connection](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html)
- [Network Connection Extension](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/dcmNetworkConnection.html)
- [Web Application](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html)
- [PDQ Service](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/pdqService.html)

### IHE (Integrating the Health Enterprise) - ITI (IT Infrastructure) framework
- [Mobile Patient Demographics Query ITI-78](https://profiles.ihe.net/ITI/PDQm/ITI-78.html)

### HL7 FHIR R4

- [REST API](http://hl7.org/fhir/http.html)

### Open Source FHIR Patient Demographics Supplier 
- [HAPI FHIR Server](https://github.com/smart-on-fhir/hapi)