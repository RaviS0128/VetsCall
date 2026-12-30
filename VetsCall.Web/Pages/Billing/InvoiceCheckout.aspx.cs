using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class InvoiceCheckout : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.PAY";
        protected void btnPay_Click(object sender, EventArgs e)
        {
            new PaymentService().RecordPayment(CurrentClinicId, Convert.ToInt32(Session["ActiveClientID"] ?? 1),
                Convert.ToInt64(txtInvoiceId.Text), ddlMode.SelectedValue, Convert.ToDecimal(txtAmount.Text), txtRef.Text.Trim(), CurrentUserId);
            litStatus.Text = "<div class='vc-alert-ok'>Payment posted and client ledger updated.</div>";
        }
    }
}