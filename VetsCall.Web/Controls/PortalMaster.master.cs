using System;
namespace VetsCall.Web.Controls
{
    public partial class PortalMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["ClientPortalID"] == null && !Request.Url.AbsolutePath.EndsWith("Login.aspx"))
                Response.Redirect("~/Login.aspx");
        }
    }
}