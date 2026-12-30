using System;
using System.Web.UI.WebControls;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class WaitingList : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "WAITINGLIST.VIEW";
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private void Bind() { gvQueue.DataSource = new WaitingListService().GetQueue(CurrentClinicId); gvQueue.DataBind(); }
        protected void gvQueue_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ToggleCart") return;
            int id = Convert.ToInt32(gvQueue.DataKeys[Convert.ToInt32(e.CommandArgument)].Value);
            new WaitingListService().ToggleCartReady(id, CurrentClinicId, CurrentUserId);
            Bind();
        }
    }
}