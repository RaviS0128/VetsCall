using System.Data;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class SearchService
    {
        private readonly SearchRepository _repo = new SearchRepository();
        public DataTable SearchClientsPatients(int? clinicId, string keyword) => _repo.Search(clinicId, keyword?.Trim());
    }
}