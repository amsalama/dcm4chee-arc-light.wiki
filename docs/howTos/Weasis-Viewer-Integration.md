For all information regarding the Weasis Medical Viewer refer [here](https://nroduit.github.io/en/).

Integration of Weasis viewer with DCM4CHEE archive 5.x. 
- To use this feature with secured version of archive (only UI secured), ensure that weasis.war version is 2.6.1 or higher. 
- This feature can not be used with secured version of archive (UI and RESTful both secured); since RESTful services need token sent by Keycloak to validate the requests. Briefly this means, when user authenticates himself using UI, Keycloak sends a token to UI client, and this token is then sent by UI to server whenever user accesses the secured RESTful services over UI. W.r.t Weasis application integrated with dcm4chee-archive, if user uses Weasis to view objects (which in turn calls WADO RESTful services of archive), currently there is no mechanism as to how Weasis shall send this token to access archive's WADO RESTful services.
- For weasis.war version 2.6.0 or lower, one may use this feature with unsecured version of archive.

## Configuration

1. Install Java Webstart, if one doesn't have it already in one's system by `sudo apt-get install icedtea-netx` for [UNIX]
2. Download the latest versions of the [weasis.war](https://sourceforge.net/projects/dcm4che/files/Weasis/) and 
[weasis-pacs-connector.war](https://sourceforge.net/projects/dcm4che/files/Weasis/weasis-pacs-connector/)
3. Open the Wildfly management console in `http://<host>:9990/`. Select the `Deployments` tab. Add the Weasis war files 
using the `Add` button (Choose Upload a new deployment or select `Replace` when the file already exists).
4. Alternatively one may deploy Weasis war files using JBoss CLI, e.g.:
````                                                     
     [standalone@localhost:9990 /] deploy $WEASIS/weasis.war
     [standalone@localhost:9990 /] deploy $WEASIS/weasis-pacs-connector.war
````

5. The default configuration in `weasis-pacs-connector.war` is meant to be used with `dcm4chee-web3`. To override this configuration 
and to be able to use it with DCM4CHEE archive 5.x versions, [download](https://github.com/nroduit/weasis-pacs-connector/tree/master/src/main/resources) 
the current `weasis-connector-default.properties` and rename it to `weasis-pacs-connector.properties`. Also download 
`dicom-dcm4chee.properties` (configuration of the dcm4chee archive)
6. Copy the files into `$Wildfly/configuration`.
7. In the `dicom-dcm4chee.properties`, comment out `arc.wado.url=${server.base.url}/wado` and add 
`arc.wado.url=${server.base.url}/dcm4chee-arc/aets/DCM4CHEE/wado`. Also to accept all the syntaxes 
(otherwise arc-light will uncompress all the images) add `wado.addparams=&transferSyntax=*`
8. Edit the configuration as needed. For example, dcm4chee may be running on a different computer than Weasis, or the 
AE Title of dcm4chee may have been changed. If so, edit `dicom-dcm4chee.properties` (Change `arc.host`, `arc.port`, and `arc.aet`).
9. To activate Weasis in dcm4chee-arc-light user interface (required DCM4CHEE archive version 5.10.2 or higher), you need 
to configure [Invoke Image Display](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Invoke-Image-Display) in archive.
10. Once the archive configuration is reloaded, you can view the patient/study in Viewer.

## Allow the 'user' Role to the access the Weasis web viewer

Note that by default, only the `admin` role can use the Weasis web viewer. Users with the `user` role cannot see the eye icon.

To allow the `user` Role to access it:

1. Log into DCM4CHEE as the admin user
2. Go to:
   1. `Configuration`
   2. `dcm4chee-arc`
   3. `Device-Extension`
   4. `Edit extension`
   5. Expand the `Child Object`
   6. Click`UI Configuration`
   7. Select `default`
   8. Click into the `Permission` box.
   9. Select the `Action - Studies - Open Viewer` permission and add role `user` in the `Accepted User Role` field.
4. Click `Save`

Full details on permissions are found here: [[UI Permission Configuration|UI-Permission-Configuration]]