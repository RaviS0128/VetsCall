using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class GoodsServicesMaster : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.CATALOG.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindCatalog();
        }

        private void BindCatalog()
        {
            gvItems.DataSource = SqlHelper.ExecuteDataTable(
                "SELECT ItemID, ItemCode, ItemName, ItemType, CategoryName, HsnSacCode, UnitFee, ServiceFee, GstRatePct, IsPriceInclusiveTax, IsInventoryTracked FROM dbo.GoodsServices WHERE IsActive=1 ORDER BY ItemID DESC",
                CommandType.Text);
            gvItems.DataBind();
        }

        protected void btnSaveItem_Click(object sender, EventArgs e)
        {
            string code = txtItemCode.Text.Trim().ToUpperInvariant();
            string name = txtItemName.Text.Trim();
            string category = txtCategory.Text.Trim();
            string hsn = txtHsnSac.Text.Trim();

            if (string.IsNullOrEmpty(code) || string.IsNullOrEmpty(name) || string.IsNullOrEmpty(category) || string.IsNullOrEmpty(hsn))
            {
                litStatus.Text = "<div class='vc-alert-err'>Item Code, Name, Category, and HSN/SAC Code are required.</div>";
                return;
            }

            decimal unitFee = 0m, serviceFee = 0m, gstRate = 0m;
            decimal.TryParse(txtUnitFee.Text.Trim(), out unitFee);
            decimal.TryParse(txtServiceFee.Text.Trim(), out serviceFee);
            decimal.TryParse(ddlGstRate.SelectedValue, out gstRate);

            try
            {
                const string sql = @"
                    INSERT INTO dbo.GoodsServices
                        (ItemCode, ItemName, ItemType, CategoryName, HsnSacCode, GstRatePct, IsPriceInclusiveTax,
                         UnitFee, ServiceFee, IsDrug, IsVaccine, IsInventoryTracked, IsLabItem, IsActive)
                    VALUES
                        (@Code, @Name, @Type, @Cat, @Hsn, @Gst, @Incl,
                         @Unit, @Srv, @Drug, @Vac, @Inv, @Lab, 1);";

                SqlHelper.ExecuteNonQuery(sql, CommandType.Text,
                    new SqlParameter("@Code", code),
                    new SqlParameter("@Name", name),
                    new SqlParameter("@Type", ddlItemType.SelectedValue),
                    new SqlParameter("@Cat", category),
                    new SqlParameter("@Hsn", hsn),
                    new SqlParameter("@Gst", gstRate),
                    new SqlParameter("@Incl", chkInclusiveTax.Checked),
                    new SqlParameter("@Unit", unitFee),
                    new SqlParameter("@Srv", serviceFee),
                    new SqlParameter("@Drug", chkDrug.Checked),
                    new SqlParameter("@Vac", chkVaccine.Checked),
                    new SqlParameter("@Inv", chkInventory.Checked),
                    new SqlParameter("@Lab", chkLab.Checked));

                litStatus.Text = "<div class='vc-alert-ok'>Saved '" + Server.HtmlEncode(name) + "' successfully! Now available in Plan Builder / OTC POS.</div>";
                txtItemCode.Text = string.Empty;
                txtItemName.Text = string.Empty;
                txtUnitFee.Text = "0.00";
                txtServiceFee.Text = "0.00";
                BindCatalog();
            }
            catch (Exception ex)
            {
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(ex.Message) + "</div>";
            }
        }
    }
}