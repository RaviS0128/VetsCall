using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Controls
{
    public partial class PatientHeaderRow : System.Web.UI.UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["ActivePatientID"] == null) return;
            DataTable dt = SqlHelper.ExecuteDataTable(@"SELECT p.PatientName, s.SpeciesName, b.BreedName, p.Gender, p.CurrentWeightKg
                FROM dbo.Patients p LEFT JOIN dbo.MasterSpecies s ON s.SpeciesID=p.SpeciesID LEFT JOIN dbo.MasterBreeds b ON b.BreedID=p.BreedID
                WHERE p.PatientID=@P", CommandType.Text, new SqlParameter("@P", Session["ActivePatientID"]));
            if (dt.Rows.Count == 0) return;
            litPatient.Text = dt.Rows[0]["PatientName"].ToString();
            litMeta.Text = $"{dt.Rows[0]["SpeciesName"]} · {dt.Rows[0]["BreedName"]} · {dt.Rows[0]["Gender"]} · {dt.Rows[0]["CurrentWeightKg"]} KG";
        }
    }
}