using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class PatientMasters : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.MASTERS.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvMaster.DataSource = SqlHelper.ExecuteDataTable("SELECT s.SpeciesName, b.BreedName FROM dbo.MasterSpecies s LEFT JOIN dbo.MasterBreeds b ON b.SpeciesID=s.SpeciesID ORDER BY s.SpeciesName", CommandType.Text); gvMaster.DataBind(); }
        }
    }
}