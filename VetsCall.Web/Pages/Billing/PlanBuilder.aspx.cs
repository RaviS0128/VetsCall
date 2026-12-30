using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using VetsCall.BAL;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class PlanBuilder : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.PLAN.EDIT";

        private DataTable PlanCart
        {
            get
            {
                if (ViewState["PlanCart"] == null)
                {
                    var dt = new DataTable();
                    dt.Columns.Add("ItemID", typeof(int));
                    dt.Columns.Add("ItemName", typeof(string));
                    dt.Columns.Add("ItemType", typeof(string));
                    dt.Columns.Add("HsnSacCode", typeof(string));
                    dt.Columns.Add("Quantity", typeof(decimal));
                    dt.Columns.Add("UnitFee", typeof(decimal));
                    dt.Columns.Add("ServiceFee", typeof(decimal));
                    dt.Columns.Add("GstRatePct", typeof(decimal));
                    dt.Columns.Add("IsInventoryTracked", typeof(bool));
                    dt.Columns.Add("LineTotal", typeof(decimal));
                    ViewState["PlanCart"] = dt;
                }
                return (DataTable)ViewState["PlanCart"];
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlItem.DataSource = SqlHelper.ExecuteDataTable(
                    "SELECT ItemID, ItemName FROM dbo.GoodsServices WHERE IsActive=1 ORDER BY ItemName", CommandType.Text);
                ddlItem.DataTextField = "ItemName";
                ddlItem.DataValueField = "ItemID";
                ddlItem.DataBind();
                BindGrid();
            }
        }

        protected void btnAddLine_Click(object sender, EventArgs e)
        {
            int itemId;
            if (!int.TryParse(ddlItem.SelectedValue, out itemId) || itemId <= 0)
            {
                litStatus.Text = "<div class='vc-alert-err'>No item selected. Please add items in Goods &amp; Services Master (or run seed script 10) first.</div>";
                return;
            }
            decimal q;
            decimal qty = decimal.TryParse(txtQty.Text, out q) && q > 0 ? q : 1m;
            DataTable dt = SqlHelper.ExecuteDataTable("SELECT * FROM dbo.GoodsServices WHERE ItemID=@ID",
                CommandType.Text, new SqlParameter("@ID", itemId));
            if (dt.Rows.Count == 0)
            {
                litStatus.Text = "<div class='vc-alert-err'>Selected item was not found.</div>";
                return;
            }

            var r = dt.Rows[0];
            decimal unit = Convert.ToDecimal(r["UnitFee"]);
            decimal fee = Convert.ToDecimal(r["ServiceFee"]);
            PlanCart.Rows.Add(itemId, r["ItemName"], r["ItemType"], r["HsnSacCode"], qty, unit, fee,
                Convert.ToDecimal(r["GstRatePct"]), Convert.ToBoolean(r["IsInventoryTracked"]), (qty * unit) + fee);
            litStatus.Text = string.Empty;
            BindGrid();
        }

        protected void gvPlanLines_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName == "RemoveRow")
            {
                PlanCart.Rows.RemoveAt(Convert.ToInt32(e.CommandArgument));
                BindGrid();
            }
        }

        private void BindGrid()
        {
            gvPlanLines.DataSource = PlanCart;
            gvPlanLines.DataBind();
            decimal sum = 0m;
            foreach (DataRow row in PlanCart.Rows)
            {
                if (row["LineTotal"] != DBNull.Value)
                    sum += (decimal)row["LineTotal"];
            }
            litPlanTotal.Text = sum.ToString("N2");
        }

        protected void btnCheckoutGst_Click(object sender, EventArgs e)
        {
            if (PlanCart.Rows.Count == 0) return;
            var lines = new List<CheckoutLineInput>();
            foreach (DataRow r in PlanCart.Rows)
            {
                lines.Add(new CheckoutLineInput
                {
                    ItemId = (int)r["ItemID"], ItemName = (string)r["ItemName"],
                    ItemType = (string)r["ItemType"], HsnSacCode = (string)r["HsnSacCode"],
                    Quantity = (decimal)r["Quantity"], UnitFee = (decimal)r["UnitFee"],
                    ServiceFee = (decimal)r["ServiceFee"], GstRatePct = (decimal)r["GstRatePct"],
                    IsInventoryTracked = (bool)r["IsInventoryTracked"], DoctorId = CurrentUserId
                });
            }

            var service = new GstInvoiceService();
            var res = service.GenerateSplitInvoices(CurrentClinicId, Session["ActiveClientID"] as int?,
                Session["ActivePatientID"] as int?, "27", "27", null, "2026-27", CurrentUserId, lines);

            PlanCart.Clear();
            BindGrid();
            litStatus.Text = $"<div class='vc-alert-ok'>Generated! Services: <b>{res.ServiceInvoiceNumber}</b> (₹{res.ServiceGrandTotal:N0}) · Goods: <b>{res.GoodsInvoiceNumber}</b> (₹{res.GoodsGrandTotal:N0})</div>";
        }
    }
}