using System;
using System.Web.UI.WebControls;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clients
{
    public partial class GlobalSearch : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CLIENTS.SEARCH.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && !string.IsNullOrWhiteSpace(Request.QueryString["q"]))
            {
                txtQuery.Text = Request.QueryString["q"];
                RunSearch();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e) => RunSearch();

        private void RunSearch()
        {
            int? clinicFilter = chkAllClinics.Checked ? (int?)null : CurrentClinicId;
            gvResults.DataSource = new SearchService().SearchClientsPatients(clinicFilter, txtQuery.Text);
            gvResults.DataBind();
        }

        protected void gvResults_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "PinPatient") return;
            int idx = Convert.ToInt32(e.CommandArgument);
            Session["ActiveClientID"] = gvResults.DataKeys[idx].Values["ClientID"];
            Session["ActivePatientID"] = gvResults.DataKeys[idx].Values["PatientID"];
            Response.Redirect("~/Pages/Dashboard/ClientPatientDashboard.aspx");
        }
    }
}