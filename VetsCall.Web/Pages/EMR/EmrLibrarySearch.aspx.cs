using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class EmrLibrarySearch : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.LIBRARY.SEARCH";
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string p = "%" + txtKw.Text.Trim() + "%";
            gvLib.DataSource = SqlHelper.ExecuteDataTable("SELECT ResourceID, ResourceType, Title FROM dbo.ResourceLibrary WHERE ClinicID=@C AND (Title LIKE @P OR BodyText LIKE @P)", CommandType.Text, new SqlParameter("@C", CurrentClinicId), new SqlParameter("@P", p));
            gvLib.DataBind();
        }
    }
}