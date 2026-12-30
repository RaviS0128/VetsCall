using System;
namespace VetsCall.Web.Pages.EMR
{
    public partial class PrintRxLabel : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            litLabel.Text = Server.HtmlEncode(Request.QueryString["rx"] ?? "Amox 250mg — Give 1 tab orally BID x 5 days");
        }
    }
}