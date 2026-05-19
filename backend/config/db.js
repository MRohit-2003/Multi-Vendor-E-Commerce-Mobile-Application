import { Sequelize } from "sequelize";
import dotenv from 'dotenv';
dotenv.config();

const requiredPgKeys = ['PG_NAME', 'PG_OWNER', 'PG_PASSWORD'];
const sslEnabled = process.env.PG_SSL === 'true' || process.env.NODE_ENV === 'production';

const commonOptions = {
  dialect: 'postgres',
  dialectOptions: sslEnabled
    ? {
        ssl: {
          require: true,
          rejectUnauthorized: false
        }
      }
    : {}
};

function createSequelize() {
  if (process.env.DATABASE_URL) {
    console.log('Database config: using DATABASE_URL');
    return new Sequelize(process.env.DATABASE_URL, commonOptions);
  }

  const missingPgKeys = requiredPgKeys.filter((key) => !process.env[key]);
  if (missingPgKeys.length > 0) {
    throw new Error(
      `Database config missing: set DATABASE_URL or set ${missingPgKeys.join(', ')}`
    );
  }

  const host = process.env.PG_HOST || 'localhost';
  if (process.env.NODE_ENV === 'production' && host === 'localhost') {
    throw new Error('Database config invalid: PG_HOST cannot be localhost in production. Set DATABASE_URL from Render PostgreSQL.');
  }

  console.log(`Database config: using PG_* variables with host ${host}`);
  return new Sequelize(process.env.PG_NAME, process.env.PG_OWNER, process.env.PG_PASSWORD, {
    ...commonOptions,
    host
  });
}

const sequelize = createSequelize();

export default sequelize;
