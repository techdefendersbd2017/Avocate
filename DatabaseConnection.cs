using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

namespace Avocate
{
    public class DatabaseConnection
    {
        private SqlConnection con;


        public DatabaseConnection()//------
        {
            con = new SqlConnection(@"Server =  103.125.255.21,9438; Database = advocatenexamaster; User Id = techdefendersbd; Password = KamrujamaN@12110;");
        }

        public SqlConnection openConnection()
        {
            con.Open();
            return con;
        }
    }
}