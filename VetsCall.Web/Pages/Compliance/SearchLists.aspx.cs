using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Compliance
{
    public partial class SearchLists : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "COMPLIANCE.LISTS.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvList.DataSource = SqlHelper.ExecuteDataTable("SELECT ClientID, FirstName, LastName, PhonePrimary, Email, City, ZipCode FROM dbo.Clients WHERE HomeClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvList.DataBind();
            }
        }
    }
}