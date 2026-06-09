import ballerina/http;

configurable string greetingPrefix = "Hello";
configurable string serviceApiKey = "default-key";

listener http:Listener httpListener = http:getDefaultListener();

service / on httpListener {

    // Health check — no auth, always 200
    resource function get health() returns string {
        return "ok";
    }

    // Returns a greeting using the GREETING_PREFIX config value
    resource function get greeting() returns string {
        return string `${greetingPrefix} from toolbox-service!`;
    }

    // Requires caller to pass x-api-key header matching SERVICE_API_KEY secret
    resource function get secure(http:Request req) returns string|http:Response {
        string|http:HeaderNotFoundError key = req.getHeader("x-api-key");
        if key is http:HeaderNotFoundError || key != serviceApiKey {
            http:Response res = new;
            res.statusCode = 401;
            res.setPayload("Unauthorized: wrong or missing x-api-key");
            return res;
        }
        return "Authorized: welcome to the secure endpoint!";
    }

    // Calls a free public joke API — teaches outbound HTTP calls
    resource function get joke() returns json|error {
        http:Client jokeClient = check new ("https://official-joke-api.appspot.com");
        return jokeClient->get("/random_joke");
    }
}
