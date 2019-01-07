For all information regarding the Weasis Medical Viewer refer [here](https://nroduit.github.io/en/).

Weasis can be integrated with DCM4CHEE Archive in one of the following modes : 

  | Archive Mode          | Archive version | Weasis version | Weasis Pacs Connector version |
  | --------------------- |---------------- | -------------- | ----------------------------- |
  | Unsecured             | 5.10.2 onwards  | Latest         | Latest                        |
  | Secure (UI only)      | 5.10.2 onwards  | Latest         | Latest                        |
  | Secure (UI & RESTful) | 5.15.1 onwards  | Latest         | 7.0.1 onwards                 |
  

## Configuration

- Install Java Webstart, if one doesn't have it already in one's system by `sudo apt-get install icedtea-netx` for [UNIX]
- Download the versions of the [weasis.war](https://sourceforge.net/projects/dcm4che/files/Weasis/) and 
[weasis-pacs-connector.war](https://sourceforge.net/projects/dcm4che/files/Weasis/weasis-pacs-connector/) as required 
(see table above)
- Open the Wildfly management console in `http://<host>:9990/`. Select the `Deployments` tab. Add the Weasis war files 
using the `Add` button (Choose Upload a new deployment or select `Replace` when the file already exists).
- Alternatively one may deploy Weasis war files using JBoss CLI, e.g.:
    ````                                                     
     [standalone@localhost:9990 /] deploy $WEASIS/weasis.war
     [standalone@localhost:9990 /] deploy $WEASIS/weasis-pacs-connector.war
    ````
  Note that `$WEASIS` shall be replaced with the path where the `.war` files were downloaded. 
- Download [weasis-pacs-connector.properties](https://raw.githubusercontent.com/nroduit/weasis-pacs-connector/master/etc/dcm4chee-arc/weasis-pacs-connector.properties)
and [dicom-dcm4chee-arc.properties](https://raw.githubusercontent.com/nroduit/weasis-pacs-connector/master/etc/dcm4chee-arc/dicom-dcm4chee-arc.properties) 
and copy the files into `$WILDFLY_HOME/standalone/configuration`. (Where `$WILDFLY_HOME` is the path where your Wildfly is running.)
- Edit the configuration as needed. For example, dcm4chee may be running on a different host than Weasis, or the 
AE Title of dcm4chee may have been changed. If so, edit `dicom-dcm4chee-arc.properties` (Change `arc.host`, `arc.port`, 
and `arc.aet`).
- To activate Weasis in dcm4chee-arc-light user interface (required DCM4CHEE archive version 5.10.2 or higher), you need 
to configure [Invoke Image Display](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Invoke-Image-Display) in archive.
- Once the archive configuration is reloaded, you can view the patient/study in Viewer.
- For Secure Archive (both UI and RESTful secured), if you want users with `user` role to see the images as well, then 
configure also [User Role Access to Viewer](https://github.com/dcm4che/dcm4chee-arc-light/wiki/User-Role-Access-to-Viewer)