using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Inventory
{
    public partial class GrnReceiving : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "INVENTORY.GRN.ADD";
        protected void btnReceive_Click(object sender, EventArgs e)
        {
            new GrnService().ReceiveBatch(CurrentClinicId, 1, Convert.ToInt32(txtItemId.Text), txtBatch.Text.Trim(), DateTime.Parse(txtExp.Text), Convert.ToDecimal(txtQty.Text), 100m, 150m, CurrentUserId);
            litStatus.Text = "<div class='vc-alert-ok'>Stock batch added to FIFO ledger.</div>";
        }
    }
}