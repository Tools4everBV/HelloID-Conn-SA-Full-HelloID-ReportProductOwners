#######################################################################
# Template: HelloID SA Powershell data source
# Name: report-helloid-self-service-product-owners | HelloID-Get-All-Product-Owners
# Date: 24-02-2026
#######################################################################

# For basic information about powershell data sources see:
# https://docs.helloid.com/en/service-automation/dynamic-forms/data-sources/powershell-data-sources.html

# Service automation variables:
# https://docs.helloid.com/en/service-automation/service-automation-variables.html

#region init

$VerbosePreference = "SilentlyContinue"
$InformationPreference = "Continue"
$WarningPreference = "Continue"

# global variables (Automation --> Variable library):
$apiKey = $portalApiKey
$apiSecret = $portalApiSecret
$baseUrl = $portalBaseUrl

# variables configured in form:
$groupName = $datasource.selectedProduct.ResourceOwnerGroupName
$groupId = $datasource.selectedProduct.ResourceOwnerGroupGuid
$productName = $datasource.selectedProduct.Name

#endregion init

#region functions
function Invoke-HelloIDRestMethod {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        $Method,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]
        $Uri,

        [object]
        $Body,

        [string]
        $ContentType = "application/json",

        [Parameter(Mandatory)]
        [System.Collections.IDictionary]
        $Headers,

        [Parameter()]
        [Boolean]
        $UsePaging = $false,

        [Parameter()]
        [Int]
        $Skip = 0,

        [Parameter()]
        [Int]
        $Take = 1000,

        [Parameter()]
        [Int]
        $TimeoutSec = 60
    )

    process {
        try {
            $splatParams = @{
                Uri             = $Uri
                Headers         = $Headers
                Method          = $Method
                ContentType     = $ContentType
                TimeoutSec      = 60
                UseBasicParsing = $true
                Verbose         = $false
                ErrorAction     = "Stop"
            }

            if ($Body) {
                Write-Information "Adding body to request in utf8 byte encoding"
                $splatParams["Body"] = ([System.Text.Encoding]::UTF8.GetBytes($Body))
            }

            if ($UsePaging -eq $true) {
                $result = [System.Collections.ArrayList]@()
                $startUri = $splatParams.Uri
                do {
                    $splatParams["Uri"] = $startUri + "?take=$($take)&skip=$($skip)"
                    $response = (Invoke-RestMethod @splatParams)
                    if ([bool]($response.PSobject.Properties.name -eq "data")) {
                        $response = $response.data
                    }
                    if ($response -is [array]) {
                        [void]$result.AddRange($response)
                    }
                    else {
                        [void]$result.Add($response)
                    }

                    $skip += $take
                } while (($response | Measure-Object).Count -eq $take)
            }
            else {
                $result = Invoke-RestMethod @splatParams
            }

            Write-Output $result
        }
        catch {
            throw $_
        }
    }
}

function Resolve-HelloIDError {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [object]
        $ErrorObject
    )
    process {
        $httpErrorObj = [PSCustomObject]@{
            ScriptLineNumber = $ErrorObject.InvocationInfo.ScriptLineNumber
            Line             = $ErrorObject.InvocationInfo.Line
            ErrorDetails     = $ErrorObject.Exception.Message
            FriendlyMessage  = $ErrorObject.Exception.Message
        }
        if (-not [string]::IsNullOrEmpty($ErrorObject.ErrorDetails.Message)) {
            $httpErrorObj.ErrorDetails = $ErrorObject.ErrorDetails.Message
        }
        elseif ($ErrorObject.Exception.GetType().FullName -eq "System.Net.WebException") {
            if ($null -ne $ErrorObject.Exception.Response) {
                $streamReaderResponse = [System.IO.StreamReader]::new($ErrorObject.Exception.Response.GetResponseStream()).ReadToEnd()
                if (-not [string]::IsNullOrEmpty($streamReaderResponse)) {
                    $httpErrorObj.ErrorDetails = $streamReaderResponse
                }
            }
        }
        try {
            $errorDetailsObject = ($httpErrorObj.ErrorDetails | ConvertFrom-Json)
            # error message can be either in [resultMsg] or [message]
            if ([bool]($errorDetailsObject.PSobject.Properties.name -eq "resultMsg")) {
                $httpErrorObj.FriendlyMessage = $errorDetailsObject.resultMsg
            }
            elseif ([bool]($errorDetailsObject.PSobject.Properties.name -eq "message")) {
                $httpErrorObj.FriendlyMessage = $errorDetailsObject.message
            }
        }
        catch {
            $httpErrorObj.FriendlyMessage = $httpErrorObj.ErrorDetails
        }
        Write-Output $httpErrorObj
    }
}
#endregion functions

#region lookup
try {
    # Create authorization headers with HelloID API key
    $actionMessage = "creating authorization headers with HelloID API key"
    Write-Information $actionMessage

    $pair = "$($apiKey):$($apiSecret)"
    $bytes = [System.Text.Encoding]::ASCII.GetBytes($pair)
    $base64 = [System.Convert]::ToBase64String($bytes)
    $key = "Basic $base64"
    $headers = @{"authorization" = $Key }

    Write-Information "Created authorization headers with HelloID API key"
    
    $actionMessage = "searching for product [$productName] owners [$groupName]"
    Write-Information $actionMessage

    
    if (-not [String]::IsNullOrEmpty($groupId)) {
        $uri = ($baseUrl + "/api/v1/groups/$groupId")
        $response = Invoke-HelloIDRestMethod -Method Get -Uri $uri -Headers $headers -ContentType "application/json" -Verbose:$false

        if (-not [String]::IsNullOrEmpty($response.groupGuid)) {
            $members = $response.users
            $membersCount = @($members).Count

            Write-information "Product owners (user count): $membersCount"

            if ($membersCount -gt 0) {
                $uri = ($baseUrl + "/api/v1/users")
                $users = Invoke-HelloIDRestMethod -Method Get -Uri $uri -Headers $headers -ContentType "application/json" -Verbose:$false -UsePaging $true
                    
                # Create hashTable with all HelloID users
                $hidUserHashtable = @{}
                foreach ($u in $users) {
                    $hidUserHashtable.Add($u.userGuid, $u)
                }
                    
                # Filter deleted or disabled users from group members
                $members = $members | Where-Object { -not $hidUserHashtable.$_.isDeleted -and $hidUserHashtable.$_.isEnabled }

                foreach ($userGuid in $members) {
                    $returnObject = @{username = $hidUserHashtable.$userGuid.username; firstName = $hidUserHashtable.$userGuid.firstName; lastName = $hidUserHashtable.$userGuid.lastName; email = $hidUserHashtable.$userGuid.contactEmail }
                    Write-output $returnObject
                }
            }
            else {
                return
            }
        }
    }       
}
catch {
    $ex = $_
    if ($ex.Exception.GetType().FullName -eq "Microsoft.PowerShell.Commands.HttpResponseException" -or
        $ex.Exception.GetType().FullName -eq "System.Net.WebException") {
        $errorObj = Resolve-HelloIDError -ErrorObject $ex
        Write-Warning "Error at Line [$($errorObj.ScriptLineNumber)]: $($errorObj.Line). Error: $($errorObj.ErrorDetails)"
        Write-Error "Error $($actionMessage). Error: $($errorObj.FriendlyMessage)"
    }
    else {
        Write-Warning "Error at Line [$($ex.InvocationInfo.ScriptLineNumber)]: $($ex.InvocationInfo.Line). Error: $($ex.Exception.Message)"
        Write-Error "Error $($actionMessage). Error: $($ex.Exception.Message)"
    }
    return
}
#endregion lookup
