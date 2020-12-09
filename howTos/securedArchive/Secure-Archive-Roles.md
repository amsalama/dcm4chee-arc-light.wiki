## Overview

In a secured archive setup there are pre-configured users / roles intended for different purposes. A user may have just 
one or more roles mapped to it. 

<table>
    <tr>
        <th>User</th>
        <th>Role</th>
        <th>Purpose</th>
        <th>Notes</th>
    </tr>
    <tr>
        <td>user</td>
        <td>user</td>
        <td>Enable access to UI and RESTful services in archive with limited functionality</td>
        <td>Eg. View / Count studies / patients etc. Requires [[UI Permission Configuration]] with assignement of <i>user</i> role</td>
    </tr>
    <tr>
        <td rowspan="6">admin</td>
        <td rowspan="1">user</td>
        <td rowspan="1">Enable access to UI and RESTful services in archive</td>
        <td colspan="2">Eg. View / Count studies / patients etc. Requires [[UI Permission Configuration]] with assignement of <i>user</i> role</td>
    </tr>
    <tr>
        <td rowspan="1">admin</td>
        <td rowspan="1">Access to extended functionality / RESTful services in archive UI</td>
        <td colspan="2">Eg. Export / Upload study etc. Requires [[UI Permission Configuration]] with assignement of <i>admin</i> role</td>
    </tr>    
    <tr>
        <td rowspan="1">&lt;SUPER_USER_ROLE&gt;</td>
        <td rowspan="1">Access to all functionality in archive UI. Security Alert - Emergency Override Started / Stopped audit emitted on logins by users with this role</td>
        <td colspan="2">Does not require [[UI Permission Configuration]]. In default dockerized archive, this env variable has value as <i>admin</i>, but it may be decoupled to a different value for eg. <i>root</i>. Accordingly a <i>root</i> user with <i>root</i> role may be configured</td>
    </tr>
    <tr>
        <td rowspan="1">ADMINISTRATOR</td>
        <td rowspan="1">Secured access to Wildfly admin console</td>
        <td colspan="2"/></td>
    </tr>
    <tr>
        <td rowspan="1">auditlog</td>
        <td rowspan="1">Secured access to elasticsearch</td>
        <td colspan="2"/></td>
    </tr>
    <tr>
        <td rowspan="1">&lt;realm-management&gt;</td>
        <td rowspan="1">Access to realm management in Keycloak admin console</td>
        <td colspan="2"><i>realm-management</i> is a Keycloak Client containing several roles mapped to it like for eg. <i>manage-clients</i> or <i>manage-users</i> etc. The default <i>admin</i> user is mapped with all of the roles mapped to this default <i>realm-management</i> Keycloak client</td>
    </tr>
</table>

As required by one's project needs, one may choose to decouple various roles by creating different users to restrict or 
limit the functionalities / usage to only a certain group of users mapped to a particular type of role. 
For eg. in default dockerized archive, _SUPER_USER_ROLE_ environment variable is set to _admin_, but it may be decoupled 
to a different value by setting it to for eg. _root_. Accordingly, a _root_ user may be configured with _root_ role 
mapped to it. Similarly, one may choose to separate a Wildfly administrator from a normal _admin_ user and so on.  
