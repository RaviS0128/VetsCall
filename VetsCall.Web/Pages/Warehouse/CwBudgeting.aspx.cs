using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Warehouse
{
    public partial class CwBudgeting : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CW.BUDGET.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                DataTable dt = SqlHelper.ExecuteDataTable("SELECT ISNULL(SUM(QtyOnHand * PurchaseCost),0) AS StockVal FROM dbo.StockBatches", CommandType.Text);
                litSummary.Text = $"<div class='vc-kpi-box'>Total On-Hand Stock Valuation<div class='vc-kpi-val'>₹{Convert.ToDecimal(dt.Rows[0]["StockVal"]):N2}</div></div>";
            }
        }
    }
}