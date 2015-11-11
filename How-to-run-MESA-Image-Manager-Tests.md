MESA Configuration
Adjust entries for Application Entity Title, host and port of DCM4CHEE in the MESA test configuration $MESA_TARGET/mesa_tests/rad/actors/imgmgr/imgmgr_test.cfg  

[//]: # These entries describe the system under test
[//]: # dcm4chee-host is the hostname or ip where the docker is running
TEST_HL7_HOST = dcm4chee-host
TEST_HL7_PORT = 2575

TEST_MPPS_AE = DCM4CHEE
TEST_MPPS_HOST = dcm4chee-host
TEST_MPPS_PORT = 11112

TEST_CSTORE_AE = DCM4CHEE
TEST_CSTORE_HOST = dcm4chee-host
TEST_CSTORE_PORT = 11112

TEST_COMMIT_AE = DCM4CHEE
TEST_COMMIT_HOST = dcm4chee-host
TEST_COMMIT_PORT = 11112

TEST_CFIND_AE = DCM4CHEE
TEST_CFIND_HOST = dcm4chee-host
TEST_CFIND_PORT = 11112

TEST_CMOVE_AE = DCM4CHEE
TEST_CMOVE_HOST = dcm4chee-host
TEST_CMOVE_PORT = 11112

TEST_PPM_AE = DCM4CHEE
TEST_PPM_HOST = dcm4chee-host
TEST_PPM_PORT = 11112
