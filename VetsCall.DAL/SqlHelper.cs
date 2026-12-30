using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace VetsCall.DAL
{
    public static class SqlHelper
    {
        public static string ConnectionString => ConfigurationManager.ConnectionStrings["VetsCallConn"].ConnectionString;

        public static DataTable ExecuteDataTable(string sql, CommandType type, params SqlParameter[] parms)
        {
            var dt = new DataTable();
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn) { CommandType = type, CommandTimeout = 60 })
            {
                if (parms != null) cmd.Parameters.AddRange(parms);
                using (var da = new SqlDataAdapter(cmd)) da.Fill(dt);
            }
            return dt;
        }

        public static int ExecuteNonQuery(string sql, CommandType type, params SqlParameter[] parms)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn) { CommandType = type, CommandTimeout = 60 })
            {
                if (parms != null) cmd.Parameters.AddRange(parms);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        public static int ExecuteNonQuery(string sql, CommandType type, SqlConnection conn, SqlTransaction tx, params SqlParameter[] parms)
        {
            using (var cmd = new SqlCommand(sql, conn, tx) { CommandType = type, CommandTimeout = 60 })
            {
                if (parms != null) cmd.Parameters.AddRange(parms);
                return cmd.ExecuteNonQuery();
            }
        }

        public static object ExecuteScalar(string sql, CommandType type, params SqlParameter[] parms)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(sql, conn) { CommandType = type, CommandTimeout = 60 })
            {
                if (parms != null) cmd.Parameters.AddRange(parms);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }

        public static void ExecuteInTransaction(Action<SqlConnection, SqlTransaction> work)
        {
            using (var conn = new SqlConnection(ConnectionString))
            {
                conn.Open();
                using (var tx = conn.BeginTransaction(IsolationLevel.ReadCommitted))
                {
                    try { work(conn, tx); tx.Commit(); }
                    catch { tx.Rollback(); throw; }
                }
            }
        }
    }
}