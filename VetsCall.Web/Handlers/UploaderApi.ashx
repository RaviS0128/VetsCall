<%@ WebHandler Language="C#" Class="VetsCall.Web.Handlers.UploaderApi" %>
using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using VetsCall.DAL;

namespace VetsCall.Web.Handlers
{
    public class UploaderApi : IHttpHandler
    {
        public void ProcessRequest(HttpContext ctx)
        {
            string reqId = ctx.Request.Form["requisitionId"] ?? "REQ-UNKNOWN";
            string vendor = ctx.Request.Form["vendor"] ?? "IDEXX";
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.ExternalLabQueue (ClinicID, LabVendor, RequisitionId, QueueStatus) VALUES (1, @V, @R, 'PENDING')",
                CommandType.Text, new SqlParameter("@V", vendor), new SqlParameter("@R", reqId));
            ctx.Response.ContentType = "application/json";
            ctx.Response.Write("{\"ok\":true}");
        }
        public bool IsReusable => false;
    }
}