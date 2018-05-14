## Overview

This feature helps the user of a non image-aware system like an EHR, PHR or RIS, to request the display of studies for a patient, 
and have the display performed by an image-aware system like an Image Display (PACS). More details related to 
[RAD-106 Invoke Image Display](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_Suppl_IID.pdf) can be found here.

## Configuration

The below configuration explained is in conjunction with open source [Weasis Viewer](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Weasis-Viewer-Integration) 
integration with archive.

### Using Archive UI

1. Go to `Menu->Configuration`, then on `Devices` page, `Edit` the `dcm4chee-arc` device. Go to `Extensions` and 
`Edit extension` of `Device Extension`. Again go to its `Extensions` and `Edit extension` of `Archive device`.
2. Add values for the following two attributes :
- Invoke Image Display Patient URL: ../../weasis-pacs-connector/IHEInvokeImageDisplay?requestType=PATIENT&patientID={}
- Invoke Image Display Study URL: ../../weasis-pacs-connector/IHEInvokeImageDisplay?requestType=STUDY&studyUID={}
and `Save` the configuration.

### Using LDAP
One may either create a LDIF file and import it to the LDAP Server by using the _ldapmodify_ command line utility.

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmInvokeImageDisplayPatientURL
        dcmInvokeImageDisplayPatientURL: ../../weasis-pacs-connector/IHEInvokeImageDisplay?requestType=PATIENT&patientID={}
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmInvokeImageDisplayStudyURL
        dcmInvokeImageDisplayStudyURL: ../../weasis-pacs-connector/IHEInvokeImageDisplay?requestType=STUDY&studyUID={}
        

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

Note : The values above starting by "../" are the default relative path when weasis-pacs-connector is installed in the same 
JBoss as dcm4chee archive. Otherwise replace the relative URL by an absolute value, 
eg: `http://YOUR-host:8080/weasis-pacs-connector/weasis-pacs-connector/IHEInvokeImageDisplay?requestType=PATIENT&patientID={}`

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) 
to understand the description of attributes.

Go to the Control tab on Configuration page in archive UI and reload the configuration.

## Testing

Once the configuration is reloaded one will be able to see the `eye` icon against the patient and/or study by expanding the 
`3 vertical dots` icon against each of the patient/study as shown below :

![invoke-image-display.png](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/invoke-image-display.png)