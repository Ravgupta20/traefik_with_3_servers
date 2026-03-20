const http = require("http");

const server = http.createServer((req, res) => {
  res.writeHead(200, { "Content-Type": "text/plain; charset=utf-8" });
  res.end("Hello from Node app 2\n");
});

const port = 3002;
server.listen(port, () => {
  console.log(`Node app 2 listening on ${port}`);
});
