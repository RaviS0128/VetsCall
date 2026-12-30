using System;
using System.Data;
using VetsCall.BAL;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class OtcPos : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.OTC.SALE";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlGoods.DataSource = SqlHelper.ExecuteDataTable("SELECT ItemID, ItemName FROM dbo.GoodsServices WHERE ItemType='GOODS' AND IsActive=1", CommandType.Text);
                ddlGoods.DataTextField = "ItemName"; ddlGoods.DataValueField = "ItemID"; ddlGoods.DataBind();
            }
        }
        protected void btnSell_Click(object sender, EventArgs e)
        {
            new OtcPosService().CompleteQuickSale(CurrentClinicId, Convert.ToInt32(ddlGoods.SelectedValue), Convert.ToDecimal(txtQty.Text), "OTC-" + DateTime.UtcNow.Ticks, CurrentUserId);
            litStatus.Text = "<div class='vc-alert-ok'>FIFO stock deducted and OTC bill ready.</div>";
        }
    }
}