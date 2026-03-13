using Microsoft.AspNetCore.Mvc;

namespace WorkflowApi.Mvc.Controllers
{
 public class HomeController : Controller
 {
 public IActionResult Index()
 {
 return View();
 }
 }
}