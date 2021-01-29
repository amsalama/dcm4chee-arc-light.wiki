## Overview

In a secured archive setup there are pre-configured users / roles intended for different purposes. A user may have just 
one or more roles mapped to it. 

<table>
    <tr>
        <th>User (Docker Env Variable)</th>
        <th>Role (Docker Env Variable)</th>
        <th>Purpose</th>
        <th>Notes</th>
    </tr>
    <tr>
        <td>user (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#auth_user">AUTH_USER</a>)</td>
        <td>user (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#auth_user_role">AUTH_USER_ROLE</a>)</td>
        <td>Enable access to UI and RESTful services in archive with limited functionality</td>
        <td>Eg. View / Count studies / patients etc. Requires [[UI Permission Configuration]] with assignment of <i>user</i> role</td>
    </tr>
    <tr>
        <td rowspan="2">keycloak-admin (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#keycloak_admin_user">KEYCLOAK_ADMIN_USER</a>)</td>
        <td>user (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#auth_user_role">AUTH_USER_ROLE</a>)</td>
        <td rowspan="1">Enable access to UI and RESTful services in archive with limited functionality</td>
        <td colspan="2">Eg. View / Count studies / patients etc. Requires [[UI Permission Configuration]] with assignment of <i>user</i> role</td>
    </tr>
    <tr>
        <td rowspan="1">All <i>realm-management</i> Client Roles</td>
        <td rowspan="1">Access to realm management in Keycloak admin console</td>
        <td colspan="2"><i>realm-management</i> is a Keycloak Client containing several roles mapped to it like for eg. <i>view-realm</i> or <i>manage-clients</i> etc. This <i>keycloak-admin</i> user is mapped with all of the <i>realm-management</i> Keycloak client's roles.</td>
    </tr>
    <tr>
        <td rowspan="2">wildfly-admin (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#wildfly_admin_user">WILDFLY_ADMIN_USER</a>)</td>
        <td>user (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#auth_user_role">AUTH_USER_ROLE</a>)</td>
        <td rowspan="1">Enable access to UI and RESTful services in archive with limited functionality</td>
        <td colspan="2">Eg. View / Count studies / patients etc. Requires [[UI Permission Configuration]] with assignment of <i>user</i> role</td>
    </tr>
    <tr>
        <td rowspan="1">ADMINISTRATOR</td>
        <td rowspan="1">Secured access to Wildfly admin console</td>
        <td colspan="2"/></td>
    </tr>
    <tr>
        <td rowspan="3">admin (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#super_user">SUPER_USER</a>)</td>
        <td>user (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#auth_user_role">AUTH_USER_ROLE</a>)</td>
        <td rowspan="1">Enable access to UI and RESTful services in archive</td>
        <td colspan="2">Eg. View / Count studies / patients etc. Requires [[UI Permission Configuration]] with assignment of <i>user</i> role</td>
    </tr>    
    <tr>
        <td rowspan="1">admin (<a href="https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#super_user_role">SUPER_USER_ROLE</a>)</td>
        <td rowspan="1">Access to all functionality / RESTful services in archive UI. Additionally, <i>Security Alert - Emergency Override Started / Stopped</i> audits emitted on logins(-outs) by users with this role</td>
        <td colspan="2">Does not require [[UI Permission Configuration]].</td>
    </tr>
    <tr>
        <td rowspan="1">auditlog</td>
        <td rowspan="1">Secured access to Elasticsearch and Kibana</td>
        <td colspan="2"/></td>
    </tr>
</table>

As required by one's project needs, one may choose to decouple various roles by creating different users to restrict or 
limit the functionalities / usage to only a certain group of users mapped to a particular type of role. 