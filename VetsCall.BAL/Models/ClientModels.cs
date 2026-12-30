using System;

namespace VetsCall.BAL.Models
{
    public class ClientDto
    {
        public int ClientId { get; set; }
        public int HomeClinicId { get; set; }
        public string Title { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string PhonePrimary { get; set; }
        public string Email { get; set; }
        public string Gstin { get; set; }
        public string City { get; set; }
    }

    public class PatientDto
    {
        public int PatientId { get; set; }
        public int ClientId { get; set; }
        public int HomeClinicId { get; set; }
        public string PatientName { get; set; }
        public int SpeciesId { get; set; }
        public int? BreedId { get; set; }
        public string Gender { get; set; }
        public decimal WeightKg { get; set; }
    }
}