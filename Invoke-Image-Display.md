## Overview

This feature helps the user of a non image-aware system like an EHR, PHR or RIS, to request the display of studies for a patient, and have the display performed by an image-aware system like an Image Display (PACS). More details related to [RAD-106 Invoke Image Display](http://ihe.net/uploadedFiles/Documents/Radiology/IHE_RAD_Suppl_IID.pdf) can be found here.

## Configuration

You may either
- create a LDIF file (e.g.):

        version: 1
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmInvokeImageDisplayPatientURL
        dcmInvokeImageDisplayPatientURL: http://display:8080/IHEInvokeImageDisplay?requestType=PATIENT&patientID={}
        -
        
        dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        changetype: modify
        add: dcmInvokeImageDisplayStudyURL
        dcmInvokeImageDisplayStudyURL: http://display:8080/IHEInvokeImageDisplay?requestType=STUDY&studyUID={}
        -
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration. 

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

## Testing

Once the configuration is reloaded you will be able to see the `eye` icon against the patient and/or study by expanding the `3 vertical dots` icon against each of the patient/study as shown below.

[[images/invoke-image-display.png]]