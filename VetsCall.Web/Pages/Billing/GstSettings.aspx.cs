using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class GstSettings : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.GST.CONFIG";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvTax.DataSource = SqlHelper.ExecuteDataTable("SELECT TaxName, ItemType, TotalRatePct, CgstPct, SgstPct, IgstPct, IsTaxInclusive FROM dbo.TaxConfigurations WHERE ClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvTax.DataBind();
            }
        }
    }
}