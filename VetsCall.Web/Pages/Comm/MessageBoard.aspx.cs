using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Comm
{
    public partial class MessageBoard : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "COMM.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvAlerts.DataSource = new CommunicationService().GetUnread(CurrentUserId); gvAlerts.DataBind(); }
        }
    }
}