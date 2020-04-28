## Run Apache DS server using Docker

s.o.:
- [Official Image of ApacheDS on Docker Hub](https://hub.docker.com/r/openmicroscopy/apacheds)

1. Follow Build and Installation sections as mentioned in above link. If you also have openLDAP running by default, it 
is advisable to use port mapping as `10389:10389` instead of `389:10389`.
2. Using [Apache Directory Studio](https://directory.apache.org/studio/), [change default password](https://directory.apache.org/apacheds/basic-ug/1.4.2-changing-admin-password.html) for 
`admin` and also [create a new partition](https://directory.apache.org/apacheds/basic-ug/1.4.3-adding-partition.html) 
for `dc=dcm4che,dc=org`. 
3. Import the `dicom.ldif`, `dcm4che.ldif`, `dcm4chee-archive.ldif` and `dcm4chee-archive-ui.ldif` into the newly 
created partition.
4. Import the `init-config.ldif` and `default-config.ldif` (or alternatively `sample-config.ldif`) to be able to start 
using ApacheDS with archive.