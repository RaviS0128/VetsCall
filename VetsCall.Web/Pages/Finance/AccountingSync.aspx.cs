using System;
using System.Text;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Finance
{
    public partial class AccountingSync : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "FINANCE.ACCOUNTING.SYNC";
        private readonly AccountingSyncService _sync = new AccountingSyncService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = DateTime.Today.AddDays(-30).ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindData();
            }
        }

        private DateTime ParseFrom()
        {
            DateTime d;
            return DateTime.TryParse(txtFrom.Text, out d) ? d : DateTime.Today.AddDays(-30);
        }

        private DateTime ParseTo()
        {
            DateTime d;
            return DateTime.TryParse(txtTo.Text, out d) ? d : DateTime.Today;
        }

        private void BindData()
        {
            gvInvoices.DataSource = _sync.GetInvoicesForSync(CurrentClinicId, ParseFrom(), ParseTo());
            gvInvoices.DataBind();
            gvLogs.DataSource = _sync.GetSyncLogs(CurrentClinicId);
            gvLogs.DataBind();
        }

        protected void btnPreview_Click(object sender, EventArgs e)
        {
            BindData();
        }

        protected void btnExportTally_Click(object sender, EventArgs e)
        {
            string xml = _sync.BuildTallySalesXml(CurrentClinicId, ParseFrom(), ParseTo());
            _sync.LogSync(CurrentClinicId, null, "TALLY_XML", "EXPORT", null, "SUCCESS", xml, "XML downloaded", CurrentUserId);
            Response.Clear();
            Response.ContentType = "application/xml";
            Response.ContentEncoding = Encoding.UTF8;
            Response.AddHeader("Content-Disposition", "attachment; filename=VetsCall_Tally_Vouchers.xml");
            Response.Write(xml);
            Response.End();
        }

        protected void btnPushTally_Click(object sender, EventArgs e)
        {
            AccountingSyncResult res = _sync.PushToTallyServer(CurrentClinicId, ParseFrom(), ParseTo(), CurrentUserId);
            string css = res.Success ? "vc-alert-ok" : "vc-alert-err";
            litStatus.Text = "<div class='" + css + "'>" + Server.HtmlEncode(res.Message) + "</div>";
            BindData();
        }

        protected void btnExportQb_Click(object sender, EventArgs e)
        {
            string json = _sync.BuildQuickBooksBatchJson(CurrentClinicId, ParseFrom(), ParseTo());
            _sync.LogSync(CurrentClinicId, null, "QUICKBOOKS", "EXPORT", null, "SUCCESS", json, "JSON downloaded", CurrentUserId);
            Response.Clear();
            Response.ContentType = "application/json";
            Response.ContentEncoding = Encoding.UTF8;
            Response.AddHeader("Content-Disposition", "attachment; filename=VetsCall_QuickBooks_Invoices.json");
            Response.Write(json);
            Response.End();
        }

        protected void btnPushQb_Click(object sender, EventArgs e)
        {
            AccountingSyncResult res = _sync.PushToQuickBooksOnline(CurrentClinicId, ParseFrom(), ParseTo(), CurrentUserId);
            string css = res.Success ? "vc-alert-ok" : "vc-alert-err";
            litStatus.Text = "<div class='" + css + "'>" + Server.HtmlEncode(res.Message) + "</div>";
            BindData();
        }
    }
}