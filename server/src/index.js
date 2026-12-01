import 'dotenv/config';

import { createApp } from './app.js';
import { connect } from './db.js';

const port = Number(process.env.PORT) || 3000;

if (process.env.NODE_ENV === 'production' && !process.env.JWT_SECRET) {
  console.error('JWT_SECRET is not set. Refusing to start in production.');
  process.exit(1);
}

const connection = await connect();
console.log(`MongoDB connected: ${connection.name}`);

createApp().listen(port, () => {
  console.log(`LocalEyes API on http://localhost:${port}`);
});
