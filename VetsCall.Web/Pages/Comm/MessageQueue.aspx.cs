using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Comm
{
    public partial class MessageQueue : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "COMM.QUEUE.VIEW";
        private readonly MessagingGatewayService _svc = new MessagingGatewayService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindQueue();
        }

        private void BindQueue()
        {
            gvQueue.DataSource = _svc.GetQueueLogs(CurrentClinicId, ddlFilter.SelectedValue);
            gvQueue.DataBind();
        }

        protected void ddlFilter_Changed(object sender, EventArgs e)
        {
            BindQueue();
        }

        protected void btnProcessQueue_Click(object sender, EventArgs e)
        {
            int sent = _svc.ProcessPendingQueue(CurrentClinicId, 25);
            litInfo.Text = "<div class='vc-alert-ok'>Queue processed. Successfully dispatched " + sent + " message(s).</div>";
            BindQueue();
        }
    }
}