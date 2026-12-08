// Copyright (c) 2026, WSO2 LLC. (http://www.wso2.com).
//
// WSO2 LLC. licenses this file to you under the Apache License,
// Version 2.0 (the "License"); you may not use this file except
// in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.

import ballerina/data.jsondata;
import ballerina/http;

listener http:Listener ep0 = new (9090);

isolated map<Lead> leadStore = {
    "lead_001": {
        id: "lead_001",
        name: "Acme Corp",
        firstName: "Jane",
        lastName: "Doe",
        status: "new",
        leadSource: "website"
    }
};

isolated int nextLeadId = 2;

isolated function nextId() returns string {
    lock {
        string id = string `lead_${nextLeadId}`;
        nextLeadId += 1;
        return id;
    }
}

service / on ep0 {
    # Delete lead
    #
    # + id - ID of the record you are acting upon
    # + xApideckAppId - The ID of your Unify application
    # + xApideckConsumerId - ID of the consumer which you want to get or push data from
    # + xApideckServiceId - Provide the service id you want to call (e.g., pipedrive). Only needed when a consumer has activated multiple integrations for a Unified API
    # + raw - Include raw response. Mostly used for debugging purposes
    # + return - returns can be any of following types 
    # http:Ok (Lead deleted)
    # http:BadRequest (Bad Request)
    # http:Unauthorized (Unauthorized)
    # http:PaymentRequired (Payment Required)
    # http:NotFound (The specified resource was not found)
    # http:UnprocessableEntity (Unprocessable)
    # http:DefaultStatusCodeResponse (Unexpected error)
    resource function delete leads/[string id](@http:Header {name: "x-apideck-app-id"} string xApideckAppId, @http:Header {name: "x-apideck-consumer-id"} string xApideckConsumerId, @http:Header {name: "x-apideck-service-id"} string? xApideckServiceId, boolean raw = false) returns DeleteLeadResponse|BadRequestResponseBadRequest|UnauthorizedResponseUnauthorized|PaymentRequiredResponsePaymentRequired|NotFoundResponseNotFound|UnprocessableResponseUnprocessableEntity|UnexpectedErrorResponseDefault {
        lock {
            if !leadStore.hasKey(id) {
                return <NotFoundResponseNotFound>{
                    body: {typeName: "NotFound", 'error: "Not Found", message: "Lead not found", statusCode: 404}
                };
            }
            _ = leadStore.remove(id);
        }
        return {
            statusCode: 200,
            data: {id: id},
            'resource: "lead",
            'service: "pipedrive",
            operation: "delete",
            status: "success"
        };
    }

    # List leads
    #
    # + xApideckAppId - The ID of your Unify application
    # + raw - Include raw response. Mostly used for debugging purposes
    # + xApideckConsumerId - ID of the consumer which you want to get or push data from
    # + xApideckServiceId - Provide the service id you want to call (e.g., pipedrive). Only needed when a consumer has activated multiple integrations for a Unified API
    # + cursor - Cursor to start from. You can find cursors for next/previous pages in the meta.cursors property of the response
    # + 'limit - Number of results to return. Minimum 1, Maximum 200, Default 20
    # + filter - Apply filters
    # + sort - Apply sorting
    # + fields - The 'fields' parameter allows API users to specify the fields they want to include in the API response. If this parameter is not present, the API will return all available fields. If this parameter is present, only the fields specified in the comma-separated string will be included in the response. Nested properties can also be requested by using a dot notation. <br /><br />Example: `fields=name,email,addresses.city`<br /><br />In the example above, the response will only include the fields "name", "email" and "addresses.city". If any other fields are available, they will be excluded
    # + return - returns can be any of following types 
    # http:Ok (Leads)
    # http:BadRequest (Bad Request)
    # http:Unauthorized (Unauthorized)
    # http:PaymentRequired (Payment Required)
    # http:NotFound (The specified resource was not found)
    # http:UnprocessableEntity (Unprocessable)
    # http:DefaultStatusCodeResponse (Unexpected error)
    resource function get leads(@http:Header {name: "x-apideck-app-id"} string xApideckAppId, @http:Header {name: "x-apideck-consumer-id"} string xApideckConsumerId, @http:Header {name: "x-apideck-service-id"} string? xApideckServiceId, string? cursor, LeadsFilter? filter, LeadsSort? sort, string? fields, boolean raw = false, int 'limit = 20) returns GetLeadsResponse|BadRequestResponseBadRequest|UnauthorizedResponseUnauthorized|PaymentRequiredResponsePaymentRequired|NotFoundResponseNotFound|UnprocessableResponseUnprocessableEntity|UnexpectedErrorResponseDefault {
        Lead[] allLeads;
        lock {
            allLeads = leadStore.toArray().cloneReadOnly();
        }
        return {
            statusCode: 200,
            data: allLeads,
            'resource: "lead",
            'service: "pipedrive",
            operation: "list",
            status: "success",
            meta: {itemsOnPage: allLeads.length(), totalCount: allLeads.length()}
        };
    }

    # Get lead
    #
    # + id - ID of the record you are acting upon
    # + xApideckAppId - The ID of your Unify application
    # + xApideckConsumerId - ID of the consumer which you want to get or push data from
    # + xApideckServiceId - Provide the service id you want to call (e.g., pipedrive). Only needed when a consumer has activated multiple integrations for a Unified API
    # + raw - Include raw response. Mostly used for debugging purposes
    # + fields - The 'fields' parameter allows API users to specify the fields they want to include in the API response. If this parameter is not present, the API will return all available fields. If this parameter is present, only the fields specified in the comma-separated string will be included in the response. Nested properties can also be requested by using a dot notation. <br /><br />Example: `fields=name,email,addresses.city`<br /><br />In the example above, the response will only include the fields "name", "email" and "addresses.city". If any other fields are available, they will be excluded
    # + return - returns can be any of following types 
    # http:Ok (Lead)
    # http:BadRequest (Bad Request)
    # http:Unauthorized (Unauthorized)
    # http:PaymentRequired (Payment Required)
    # http:NotFound (The specified resource was not found)
    # http:UnprocessableEntity (Unprocessable)
    # http:DefaultStatusCodeResponse (Unexpected error)
    resource function get leads/[string id](@http:Header {name: "x-apideck-app-id"} string xApideckAppId, @http:Header {name: "x-apideck-consumer-id"} string xApideckConsumerId, @http:Header {name: "x-apideck-service-id"} string? xApideckServiceId, string? fields, boolean raw = false) returns GetLeadResponse|BadRequestResponseBadRequest|UnauthorizedResponseUnauthorized|PaymentRequiredResponsePaymentRequired|NotFoundResponseNotFound|UnprocessableResponseUnprocessableEntity|UnexpectedErrorResponseDefault {
        Lead found;
        lock {
            Lead? existing = leadStore[id];
            if existing is () {
                return <NotFoundResponseNotFound>{
                    body: {typeName: "NotFound", 'error: "Not Found", message: "Lead not found", statusCode: 404}
                };
            }
            found = existing.cloneReadOnly();
        }
        if fields is string {
            map<anydata> full = found;
            map<anydata> projected = {};
            foreach string rawField in re `,`.split(fields) {
                string key = rawField.trim();
                int? dotIdx = key.indexOf(".");
                key = dotIdx is int ? key.substring(0, dotIdx) : key;
                if full.hasKey(key) {
                    projected[key] = full[key];
                }
            }
            found = checkpanic projected.cloneWithType(Lead);
        }
        return {
            statusCode: 200,
            data: found,
            'resource: "lead",
            'service: "pipedrive",
            operation: "get",
            status: "success"
        };
    }

    # Update lead
    #
    # + id - ID of the record you are acting upon
    # + xApideckAppId - The ID of your Unify application
    # + xApideckConsumerId - ID of the consumer which you want to get or push data from
    # + xApideckServiceId - Provide the service id you want to call (e.g., pipedrive). Only needed when a consumer has activated multiple integrations for a Unified API
    # + raw - Include raw response. Mostly used for debugging purposes
    # + payload - Lead fields to update on the existing lead in the connected CRM 
    # + return - returns can be any of following types 
    # http:Ok (Lead updated)
    # http:BadRequest (Bad Request)
    # http:Unauthorized (Unauthorized)
    # http:PaymentRequired (Payment Required)
    # http:NotFound (The specified resource was not found)
    # http:UnprocessableEntity (Unprocessable)
    # http:DefaultStatusCodeResponse (Unexpected error)
    resource function patch leads/[string id](@http:Header {name: "x-apideck-app-id"} string xApideckAppId, @http:Header {name: "x-apideck-consumer-id"} string xApideckConsumerId, @http:Header {name: "x-apideck-service-id"} string? xApideckServiceId, @http:Payload Lead payload, boolean raw = false) returns UpdateLeadResponse|BadRequestResponseBadRequest|UnauthorizedResponseUnauthorized|PaymentRequiredResponsePaymentRequired|NotFoundResponseNotFound|UnprocessableResponseUnprocessableEntity|UnexpectedErrorResponseDefault {
        map<anydata> & readonly payloadMap = (<map<anydata>>payload).cloneReadOnly();
        lock {
            Lead? existing = leadStore[id];
            if existing is () {
                return <NotFoundResponseNotFound>{
                    body: {typeName: "NotFound", 'error: "Not Found", message: "Lead not found", statusCode: 404}
                };
            }
            map<anydata> merged = {};
            foreach [string, anydata] [key, val] in (<map<anydata>>existing).entries() {
                merged[key] = val;
            }
            foreach [string, anydata] [key, val] in payloadMap.entries() {
                if key == "id" {
                    continue;
                }
                merged[key] = val;
            }
            Lead updated = checkpanic merged.cloneWithType(Lead);
            leadStore[id] = updated;
        }
        return {
            statusCode: 200,
            data: {id: id},
            'resource: "lead",
            'service: "pipedrive",
            operation: "update",
            status: "success"
        };
    }

    # Create lead
    #
    # + xApideckAppId - The ID of your Unify application
    # + raw - Include raw response. Mostly used for debugging purposes
    # + xApideckConsumerId - ID of the consumer which you want to get or push data from
    # + xApideckServiceId - Provide the service id you want to call (e.g., pipedrive). Only needed when a consumer has activated multiple integrations for a Unified API
    # + payload - Lead fields to create in the connected CRM through Apideck Unify 
    # + return - returns can be any of following types 
    # http:Created (Lead created)
    # http:BadRequest (Bad Request)
    # http:Unauthorized (Unauthorized)
    # http:PaymentRequired (Payment Required)
    # http:NotFound (The specified resource was not found)
    # http:UnprocessableEntity (Unprocessable)
    # http:DefaultStatusCodeResponse (Unexpected error)
    resource function post leads(@http:Header {name: "x-apideck-app-id"} string xApideckAppId, @http:Header {name: "x-apideck-consumer-id"} string xApideckConsumerId, @http:Header {name: "x-apideck-service-id"} string? xApideckServiceId, @http:Payload Lead payload, boolean raw = false) returns CreateLeadResponse|BadRequestResponseBadRequest|UnauthorizedResponseUnauthorized|PaymentRequiredResponsePaymentRequired|NotFoundResponseNotFound|UnprocessableResponseUnprocessableEntity|UnexpectedErrorResponseDefault {
        string id = nextId();
        Lead created = {...payload};
        created.id = id;
        lock {
            leadStore[id] = created.cloneReadOnly();
        }
        return {
            statusCode: 201,
            data: {id: id},
            'resource: "lead",
            'service: "pipedrive",
            operation: "add",
            status: "success"
        };
    }
}

// Service-mode response types. `bal openapi --mode client` collapses 4XX/5XX
// to `error` and never emits these, so they are defined here for the mock only.
public type BadRequestResponseBadRequest record {|
    *http:BadRequest;
    BadRequestResponse body;
|};

public type NotFoundResponseNotFound record {|
    *http:NotFound;
    NotFoundResponse body;
|};

public type PaymentRequiredResponsePaymentRequired record {|
    *http:PaymentRequired;
    PaymentRequiredResponse body;
|};

public type UnauthorizedResponseUnauthorized record {|
    *http:Unauthorized;
    UnauthorizedResponse body;
|};

public type UnexpectedErrorResponseDefault record {|
    *http:DefaultStatusCodeResponse;
    UnexpectedErrorResponse body;
|};

public type UnprocessableResponseUnprocessableEntity record {|
    *http:UnprocessableEntity;
    UnprocessableResponse body;
|};

public type BadRequestResponse record {
    # The type of error returned
    @jsondata:Name {value: "type_name"}
    string typeName?;
    # Link to documentation of error type
    string ref?;
    # HTTP status code
    @jsondata:Name {value: "status_code"}
    decimal statusCode?;
    # Contains parameter or domain specific information related to the error and why it occurred
    string|record {} detail?;
    # Contains an explanation of the status_code as defined in HTTP/1.1 standard (RFC 7231)
    string 'error?;
    # A human-readable message providing more details about the error
    string message?;
    # Contains downstream errors returned from the connector. Only present when type_name is ConnectorExecutionError
    @jsondata:Name {value: "downstream_errors"}
    BadRequestResponseDownstreamErrors[] downstreamErrors?;
};

public type NotFoundResponse record {
    # The type of error returned
    @jsondata:Name {value: "type_name"}
    string typeName?;
    # Link to documentation of error type
    string ref?;
    # HTTP status code
    @jsondata:Name {value: "status_code"}
    decimal statusCode?;
    # Contains parameter or domain specific information related to the error and why it occurred
    string|record {} detail?;
    # Contains an explanation of the status_code as defined in HTTP/1.1 standard (RFC 7231)
    string 'error?;
    # A human-readable message providing more details about the error
    string message?;
};

public type PaymentRequiredResponse record {
    # The type of error returned
    @jsondata:Name {value: "type_name"}
    string typeName?;
    # Link to documentation of error type
    string ref?;
    # HTTP status code
    @jsondata:Name {value: "status_code"}
    decimal statusCode?;
    # Contains parameter or domain specific information related to the error and why it occurred
    string detail?;
    # Contains an explanation of the status_code as defined in HTTP/1.1 standard (RFC 7231)
    string 'error?;
    # A human-readable message providing more details about the error
    string message?;
};

public type UnauthorizedResponse record {
    # The type of error returned
    @jsondata:Name {value: "type_name"}
    string typeName?;
    # Link to documentation of error type
    string ref?;
    # HTTP status code
    @jsondata:Name {value: "status_code"}
    decimal statusCode?;
    # Contains parameter or domain specific information related to the error and why it occurred
    string|record {string 'type?; string message?; record {record {} request?; record {} response?; string message?; string code?; decimal credentials_expire_at_ms?; decimal retry_after_ms?; decimal cooldown_remaining_ms?;} debug?;} detail?;
    # Contains an explanation of the status_code as defined in HTTP/1.1 standard (RFC 7231)
    string 'error?;
    # A human-readable message providing more details about the error
    string message?;
};

public type UnexpectedErrorResponse record {
    # The type of error returned
    @jsondata:Name {value: "type_name"}
    string typeName?;
    # Link to documentation of error type
    string ref?;
    # HTTP status code
    @jsondata:Name {value: "status_code"}
    decimal statusCode?;
    # Contains parameter or domain specific information related to the error and why it occurred
    string|record {} detail?;
    # Contains an explanation of the status_code as defined in HTTP/1.1 standard (RFC 7231)
    string 'error?;
    # A human-readable message providing more details about the error
    string message?;
};

public type UnprocessableResponse record {
    # The type of error returned
    @jsondata:Name {value: "type_name"}
    string typeName?;
    # Link to documentation of error type
    string ref?;
    # HTTP status code
    @jsondata:Name {value: "status_code"}
    decimal statusCode?;
    # Contains parameter or domain specific information related to the error and why it occurred
    string|record {} detail?;
    # Contains an explanation of the status_code as defined in HTTP/1.1 standard (RFC 7231)
    string 'error?;
    # A human-readable message providing more details about the error
    string message?;
};

public type BadRequestResponseDownstreamErrors record {
    # Error code from the downstream provider
    string code?;
    # Additional error details
    string detail?;
    # Error message from the downstream provider
    string message?;
};
