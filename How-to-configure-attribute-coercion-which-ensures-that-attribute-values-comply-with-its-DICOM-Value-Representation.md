## Configuration

You may 
- create a LDIF file (e.g.):

        version: 1
        dn: cn=Correct VR,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
        objectClass: dcmArchiveAttributeCoercion
        cn: Correct VR
        dcmDIMSE: C_STORE_RQ
        dicomTransferRole: SCP
        dcmAETitle: CORRECT_VR
        dcmNoKeywords: TRUE
        dcmURI: ${jboss.server.temp.url}/dcm4chee-arc/correct-vr.xsl
		
    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

One may refer to [Archive Attribute Coercion](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveAttributeCoercion.html#id1) to understand the description of attributes.

Note : Pull the latest dcm4chee-arc-light code to get the updated stylesheets and  build your project. Then re-import the `dcm4chee-arc-conf-data-5.x.zip` in the `dicomVendorData` attribute on `dcm4chee-arc` device level.

Go to the Control tab in archive UI and reload your Archive configuration.
