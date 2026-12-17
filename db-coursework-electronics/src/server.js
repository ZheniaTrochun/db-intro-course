const app = require('./app');

const port = Number(process.env.PORT || 3000);
app.listen(port, (err) => {
  if (err) throw err;
  console.log(`Сервер працює: http://localhost:${port}`);
});
