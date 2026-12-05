using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

namespace Avocate
{
    public class DatabaseConnection
    {
        private readonly string connectionString;

        public DatabaseConnection()
        {
            connectionString = @"Server=103.125.255.21,9438;Database=advocatenexamaster;User Id=techdefendersbd;Password=KamrujamaN@12110;";
        }

        // প্রতিবার কল করলে সম্পূর্ণ নতুন SqlConnection object তৈরি ও Open করে রিটার্ন করবে
        public SqlConnection openConnection()
        {
            SqlConnection con = new SqlConnection(connectionString);
            con.Open();
            return con;
        }
    }
}