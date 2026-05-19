import { Sequelize } from "sequelize";
import dotenv from 'dotenv';
dotenv.config();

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

const sequelize = process.env.DATABASE_URL
  ? new Sequelize(process.env.DATABASE_URL, commonOptions)
  : new Sequelize(process.env.PG_NAME, process.env.PG_OWNER, process.env.PG_PASSWORD, {
      ...commonOptions,
      host: process.env.PG_HOST || 'localhost'
    });

export default sequelize;
