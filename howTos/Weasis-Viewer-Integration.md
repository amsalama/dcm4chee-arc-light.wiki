For all information regarding the Weasis Medical Viewer refer [here](https://nroduit.github.io/en/).

Weasis can be integrated with DCM4CHEE Archive in one of the following modes : 

  | Archive Mode          | Archive version | Weasis version | Weasis Pacs Connector version |
  | --------------------- |---------------- | -------------- | ----------------------------- |
  | Unsecured             | 5.10.2 onwards  | Latest         | Latest                        |
  | Secure (UI only)      | 5.10.2 onwards  | Latest         | Latest                        |
  | Secure (UI & RESTful) | 5.15.1 onwards  | Latest         | 7.0.1 onwards                 |
  

## Configuration

- Follow the instructions described [here](https://nroduit.github.io/en/getting-started/dcm4chee/#for-dcm4chee-arc-light).
- Once the archive configuration is reloaded, you can view the patient/study in Viewer.
- For Secure Archive (both UI and RESTful secured), if you want users with `user` role to see the images as well, then 
configure also [User Role Access to Viewer](https://github.com/dcm4che/dcm4chee-arc-light/wiki/User-Role-Access-to-Viewer)