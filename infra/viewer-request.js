// CloudFront function (viewer request) for onespherelabs.com.au.
// Sends www to the main domain, and serves /about from /about.html so that
// addresses that worked on Amplify keep working.
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    var host = request.headers.host ? request.headers.host.value : '';

    if (host === 'www.onespherelabs.com.au') {
        return {
            statusCode: 301,
            statusDescription: 'Moved Permanently',
            headers: { location: { value: 'https://onespherelabs.com.au' + uri } }
        };
    }

    if (uri === '/') {
        request.uri = '/index.html';
    } else {
        if (uri.endsWith('/')) uri = uri.slice(0, -1);
        if (uri.split('/').pop().indexOf('.') === -1) uri += '.html';
        request.uri = uri;
    }
    return request;
}
