# HelloID-Conn-SA-Full-HelloID-ReportProductOwners

| :information_source: Information                                                                                                                                                                                                                                                                                                                                                          |
|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| This repository contains the connector and configuration code only. The implementer is responsible for acquiring the connection details such as username, password, certificate, etc. You might even need to sign a contract or agreement with the supplier before implementing this connector. Please contact the client's application manager to coordinate the connector requirements. |

## Description
_HelloID-Conn-SA-Full-HelloID-ReportProductOwners_ is a template designed for use with HelloID Service Automation (SA) Delegated Forms. It can be imported into HelloID and customized according to your requirements. 

This HelloID Service Automation Delegated Form provides a report containing the members of a HelloID Self Service product owner group. The following options are available:
 1. Select one of the available HelloID Self Service Products
 2. The members of the Resource Owner group are shown that are not disabled or deleted
 3. Download the report data to CSV format

## Getting started
### Requirements

- **HelloID API Key and Secret**:<br>
  API credentials are provided automatically when running the script inside HelloID. Ensure that API credentials are generated and saved in the HelloID Admin Panel beforehand.

### Connection settings

The following built-in system variables are used by the connector.

| Setting         | Description                                                       | Mandatory |
|-----------------|-------------------------------------------------------------------|-----------|
| portalBaseUrl   | Base URL of the HelloID portal.                                   | Yes       |
| portalApiKey    | API Key for accessing HelloID Self Service products and users.    | Yes       |
| portalApiSecret | API Secret for accessing HelloID Self Service products and users. | Yes       |

## Remarks

### CSV Download Feature
- **Client-Side Download**: The form includes a CSV download button that allows users to export the report data directly from their browser without requiring server-side file generation.

### No Task Actions
- **Report Only**: This delegated form is designed for reporting purposes only and does not perform any actions on the accounts. The task script is a placeholder that performs no operations.

## Development resources

### API endpoints

The following endpoints are used by the connector:

| Endpoint              | Method | Description                                      |
|-----------------------|--------|--------------------------------------------------|
| /api/v1/products      | GET    | Retrieve all HelloID products                    |
| /api/v1/products/{id} | GET    | Retrieve specific HelloID product                |
| /api/v1/groups/{id}   | GET    | Retrieve group details for resource owner groups |
| /api/v1/users         | GET    | Retrieve user details for resource owners        |

### API documentation

For more information, refer to the [HelloID API documentation](https://apidocs.helloid.com/).

## Getting help
> :bulb: **Tip:**  
> _For more information on Delegated Forms, please refer to our [documentation](https://docs.helloid.com/en/service-automation/delegated-forms.html) pages_.

## HelloID docs
The official HelloID documentation can be found at: https://docs.helloid.com/