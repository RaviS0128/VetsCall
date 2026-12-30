using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clinical
{
    public partial class FormularyMaster : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CLINICAL.FORMULARY.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvRules.DataSource = SqlHelper.ExecuteDataTable("SELECT r.RuleID, g.ItemName, r.Route, r.DefaultDoseMgPerKg, r.MinDoseMgPerKg, r.MaxDoseMgPerKg, r.FrequencyText FROM dbo.FormularyRules r INNER JOIN dbo.GoodsServices g ON g.ItemID=r.ItemID", CommandType.Text);
                gvRules.DataBind();
            }
        }
    }
}