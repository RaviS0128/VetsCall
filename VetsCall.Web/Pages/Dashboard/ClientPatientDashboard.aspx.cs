using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Dashboard
{
    public partial class ClientPatientDashboard : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "DASHBOARD.PATIENT.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["ActiveClientID"] != null)
            {
                gvLedger.DataSource = new ClientLedgerService().GetLedger(Convert.ToInt32(Session["ActiveClientID"]));
                gvLedger.DataBind();
            }
        }
    }
}