using System;
using System.Web.Security;

namespace VetsCall.Web.Controls
{
    public partial class PortalMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["ClientPortalID"] == null && !Request.Url.AbsolutePath.EndsWith("Login.aspx"))
            {
                Response.Redirect("~/Login.aspx", true);
                return;
            }
            string tName = Convert.ToString(Session["TenantName"] ?? "Vets Call");
            litPortalBrand.Text = Server.HtmlEncode(tName) + " — Pet Owner Portal";
            string logo = Convert.ToString(Session["TenantLogoUrl"] ?? "");
            if (!string.IsNullOrEmpty(logo))
            {
                imgPortalLogo.ImageUrl = ResolveUrl(logo);
                imgPortalLogo.Visible = true;
            }
        }

        protected void lnkPortalLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            FormsAuthentication.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}