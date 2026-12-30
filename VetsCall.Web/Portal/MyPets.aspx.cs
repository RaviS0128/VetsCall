using System;
using VetsCall.BAL;

namespace VetsCall.Web.Portal
{
    public partial class MyPets : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvPets.DataSource = new ClientPortalService().GetSummary(Convert.ToInt32(Session["ClientPortalID"] ?? 1)); gvPets.DataBind(); }
        }
    }
}