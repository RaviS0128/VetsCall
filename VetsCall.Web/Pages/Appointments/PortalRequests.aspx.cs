using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class PortalRequests : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "APPOINTMENTS.PORTAL.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvReq.DataSource = SqlHelper.ExecuteDataTable("SELECT RequestID, RequestType, PreferredDate, Details, Status FROM dbo.PortalRequests WHERE ClinicID=@C ORDER BY CreatedAt DESC",
                    CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvReq.DataBind();
            }
        }
    }
}