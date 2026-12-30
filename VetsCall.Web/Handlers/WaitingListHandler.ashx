<%@ WebHandler Language="C#" Class="VetsCall.Web.Handlers.WaitingListHandler" %>
using System;
using System.Data;
using System.Web;
using System.Web.Script.Serialization;
using VetsCall.BAL;

namespace VetsCall.Web.Handlers
{
    public class WaitingListHandler : IHttpHandler
    {
        public void ProcessRequest(HttpContext ctx)
        {
            ctx.Response.ContentType = "application/json";
            int clinicId = int.TryParse(ctx.Request["clinicId"], out int c) ? c : 1;
            DataTable dt = new WaitingListService().GetQueue(clinicId);
            var rows = new System.Collections.Generic.List<object>();
            foreach (DataRow r in dt.Rows)
                rows.Add(new { id = r["AppointmentID"], pet = r["PatientName"], owner = r["ClientName"], status = r["Status"], ready = r["IsCartReady"], waitMins = r["WaitMinutes"] });
            ctx.Response.Write(new JavaScriptSerializer().Serialize(rows));
        }
        public bool IsReusable => false;
    }
}