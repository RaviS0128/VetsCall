using System;
using VetsCall.BAL;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class WaitingListTV : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int clinicId = int.TryParse(Request.QueryString["clinicId"], out int c) ? c : 1;
            gvTv.DataSource = new WaitingListService().GetQueue(clinicId);
            gvTv.DataBind();
        }
    }
}