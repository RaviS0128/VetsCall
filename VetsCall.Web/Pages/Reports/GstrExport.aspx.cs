using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Reports
{
    public partial class GstrExport : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "REPORTS.GSTR.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvGstr.DataSource = SqlHelper.ExecuteDataTable("SELECT HsnSacCode, SUM(Quantity) AS Qty, SUM(TaxableValue) AS Taxable, SUM(CgstAmount) AS CGST, SUM(SgstAmount) AS SGST, SUM(IgstAmount) AS IGST FROM dbo.InvoiceItems GROUP BY HsnSacCode", CommandType.Text);
                gvGstr.DataBind();
            }
        }
    }
}