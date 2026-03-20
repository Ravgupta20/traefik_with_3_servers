const http = require("http");

const server = http.createServer((req, res) => {
  res.writeHead(200, { "Content-Type": "text/plain; charset=utf-8" });
  res.end("Hello from Node app 3\n");
});

const port = 3003;
server.listen(port, () => {
  console.log(`Node app 3 listening on ${port}`);
});
