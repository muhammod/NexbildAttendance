import SwiftUI

// MARK: - Supported Languages
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case mandarin = "zh"
    case bengali = "bn"
    case arabic = "ar"
    case hindi = "hi"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .mandarin: return "中文"
        case .bengali: return "বাংলা"
        case .arabic: return "العربية"
        case .hindi: return "हिन्दी"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .spanish: return "🇪🇸"
        case .mandarin: return "🇨🇳"
        case .bengali: return "🇧🇩"
        case .arabic: return "🇸🇦"
        case .hindi: return "🇮🇳"
        }
    }

    var isRTL: Bool { self == .arabic }
}

// MARK: - Localization Keys
enum L {
    // App-wide
    static var appName: String { t("NEXBILD ATTENDANCE") }

    // Tabs
    static var dashboard: String { t("Dashboard") }
    static var employees: String { t("Employees") }
    static var history: String { t("History") }
    static var settings: String { t("Settings") }

    // Dashboard
    static var present: String { t("Present") }
    static var pending: String { t("Pending") }
    static var hours: String { t("Hours") }
    static var takeAttendance: String { t("Take Attendance") }
    static var incidentReport: String { t("Incident Report") }
    static var newRFI: String { t("New RFI") }
    static var dailyWorkLog: String { t("Daily Work Log") }
    static var manageTeam: String { t("Manage Team") }
    static var workersOnProject: String { t("workers on this project") }
    static var todaysActivity: String { t("Today's Activity") }
    static var selectProject: String { t("Select Project") }
    static var switchProject: String { t("Switch Project") }
    static var workers: String { t("workers") }

    // Employees
    static var centralHub: String { t("Central Employee Hub") }
    static var add: String { t("Add") }
    static var searchEmployees: String { t("Search employees...") }
    static var name: String { t("Name") }
    static var trade: String { t("Trade") }
    static var dateAdded: String { t("Date Added") }
    static var all: String { t("All") }
    static var noEmployees: String { t("No Employees") }
    static var noResults: String { t("No Results") }
    static var addFirstEmployee: String { t("Tap + Add to create your first employee") }
    static var tryDifferent: String { t("Try a different search term") }
    static var notAssigned: String { t("Not assigned to any project") }
    static var onFile: String { t("on file") }
    static var addEmployee: String { t("Add Employee") }
    static var fullName: String { t("Full Name") }
    static var badgeID: String { t("Badge / Employee ID") }
    static var phone: String { t("Phone") }
    static var photo: String { t("Photo") }
    static var oshaCards: String { t("OSHA Cards & IDs") }
    static var addID: String { t("Add ID / OSHA Card") }
    static var save: String { t("Save") }
    static var cancel: String { t("Cancel") }
    static var done: String { t("Done") }
    static var close: String { t("Close") }
    static var deactivate: String { t("Deactivate") }
    static var employeeDetails: String { t("Employee Details") }
    static var assignedProjects: String { t("Assigned Projects") }
    static var projectTeam: String { t("Project Team") }
    static var employeesAssigned: String { t("employees assigned") }
    static var noWorkersAssigned: String { t("No Workers Assigned") }
    static var addFromHub: String { t("Tap + Add to assign from the central hub") }
    static var removeFromProject: String { t("Remove from Project?") }
    static var removeOnly: String { t("This only removes them from this project. They stay in the central hub.") }
    static var remove: String { t("Remove") }
    static var available: String { t("available") }
    static var selected: String { t("selected") }
    static var assign: String { t("Assign") }
    static var allAssigned: String { t("All employees are already assigned") }
    static var takePhoto: String { t("Take Photo") }
    static var uploadFromDevice: String { t("Upload from Device") }
    static var retake: String { t("Retake") }
    static var usePhoto: String { t("Use Photo") }
    static var employeePhoto: String { t("Employee Photo") }

    // Attendance
    static var attendance: String { t("Attendance") }
    static var checkIn: String { t("Check In") }
    static var checkOut: String { t("Check Out") }
    static var signature: String { t("Signature") }
    static var skip: String { t("Skip") }
    static var clear: String { t("Clear") }
    static var onSite: String { t("On-site") }
    static var offSite: String { t("Off-site") }
    static var remarks: String { t("Remarks") }

    // History
    static var calendar: String { t("Calendar") }
    static var list: String { t("List") }
    static var summary: String { t("Summary") }
    static var exportCenter: String { t("Export Center") }
    static var incidents: String { t("Incidents") }
    static var rfis: String { t("RFIs") }
    static var records: String { t("records") }
    static var reports: String { t("reports") }
    static var requests: String { t("requests") }
    static var noHistory: String { t("No history") }
    static var workDays: String { t("Work Days") }
    static var totalHours: String { t("Total Hours") }
    static var avgHrsDay: String { t("Avg Hrs/Day") }
    static var employeeBreakdown: String { t("Employee Breakdown") }
    static var days: String { t("days") }

    // Export
    static var generateReports: String { t("Generate and share reports") }
    static var reportPeriod: String { t("REPORT PERIOD") }
    static var daily: String { t("Daily") }
    static var monthly: String { t("Monthly") }
    static var yearly: String { t("Yearly") }
    static var custom: String { t("Custom") }
    static var selectDate: String { t("Select Date") }
    static var selectMonth: String { t("Select Month") }
    static var selectYear: String { t("Select Year") }
    static var from: String { t("From") }
    static var to: String { t("To") }
    static var includeInReport: String { t("INCLUDE IN REPORT") }
    static var attendanceRecords: String { t("Attendance Records") }
    static var incidentReports: String { t("Incident Reports") }
    static var rfiRequests: String { t("RFI Requests") }
    static var dailyWorkLogs: String { t("Daily Work Logs") }
    static var exportFormat: String { t("EXPORT FORMAT") }
    static var exportCombined: String { t("Export Combined Report") }
    static var attendanceOnly: String { t("Attendance Only") }
    static var incidentsOnly: String { t("Incidents Only") }
    static var rfisOnly: String { t("RFIs Only") }

    // Settings
    static var regularHoursLimit: String { t("Regular Hours Limit") }
    static var beyondOT: String { t("Beyond this = overtime") }
    static var projects: String { t("Projects") }
    static var addProject: String { t("Add Project") }
    static var subscription: String { t("Subscription") }
    static var freeTrial: String { t("Free Trial") }
    static var trialActive: String { t("14-day trial active") }
    static var plan: String { t("Plan") }
    static var trialExpires: String { t("Trial Expires") }
    static var workersLimit: String { t("Workers Limit") }
    static var projectsLimit: String { t("Projects Limit") }
    static var unlimited: String { t("Unlimited (Trial)") }
    static var upgradePro: String { t("Upgrade to Pro") }
    static var version: String { t("Version") }
    static var builtBy: String { t("Built by") }
    static var signOut: String { t("Sign Out") }
    static var language: String { t("Language") }
    static var changeLanguage: String { t("Change Language") }
    static var editCompany: String { t("Edit Company") }
    static var createProject: String { t("Create Project") }
    static var editProject: String { t("Edit Project") }
    static var status: String { t("Status") }
    static var active: String { t("active") }
    static var paused: String { t("paused") }
    static var completed: String { t("completed") }
    static var projectManager: String { t("Project Manager") }

    // Login
    static var signIn: String { t("Sign In") }
    static var email: String { t("Email") }
    static var password: String { t("Password") }
    static var enterEmail: String { t("Enter your email") }
    static var enterPassword: String { t("Enter your password") }
    static var invalidCredentials: String { t("Invalid email or password") }

    // Work Log
    static var workPerformed: String { t("Work Performed") }
    static var weather: String { t("Weather") }
    static var delaysIssues: String { t("Delays / Issues") }
    static var safetyNotes: String { t("Safety Notes") }
    static var materialsUsed: String { t("Materials Used") }
    static var equipmentUsed: String { t("Equipment Used") }
    static var visitorsOnSite: String { t("Visitors on Site") }
    static var photos: String { t("Photos") }
    static var submit: String { t("Submit") }
    static var submitReport: String { t("Submit Report") }
    static var submitRFI: String { t("Submit RFI") }

    // Incident
    static var type: String { t("Type") }
    static var severity: String { t("Severity") }
    static var description: String { t("Description") }
    static var witnesses: String { t("Witnesses") }

    // RFI
    static var subject: String { t("Subject") }
    static var category: String { t("Category") }
    static var priority: String { t("Priority") }
    static var requestedFrom: String { t("Requested From") }
}

// MARK: - Translation Engine
private func t(_ key: String) -> String {
    let lang = AppLanguage(rawValue: UserDefaults.standard.string(forKey: "appLanguage") ?? "en") ?? .english
    if lang == .english { return key }
    return translations[lang]?[key] ?? key
}

// MARK: - Translation Dictionaries
private let translations: [AppLanguage: [String: String]] = [
    .spanish: [
        "NEXBILD ATTENDANCE": "NEXBILD ASISTENCIA",
        "Dashboard": "Panel", "Employees": "Empleados", "History": "Historial", "Settings": "Ajustes",
        "Present": "Presentes", "Pending": "Pendientes", "Hours": "Horas",
        "Take Attendance": "Tomar Asistencia", "Incident Report": "Reporte de Incidente",
        "New RFI": "Nueva RFI", "Daily Work Log": "Registro Diario",
        "Manage Team": "Gestionar Equipo", "workers on this project": "trabajadores en este proyecto",
        "Today's Activity": "Actividad de Hoy", "Select Project": "Seleccionar Proyecto",
        "Switch Project": "Cambiar Proyecto", "workers": "trabajadores",
        "Central Employee Hub": "Hub Central de Empleados", "Add": "Agregar",
        "Search employees...": "Buscar empleados...", "Name": "Nombre", "Trade": "Oficio",
        "Date Added": "Fecha de Ingreso", "All": "Todos",
        "No Employees": "Sin Empleados", "No Results": "Sin Resultados",
        "Tap + Add to create your first employee": "Toca + Agregar para crear tu primer empleado",
        "Try a different search term": "Intenta con otro término",
        "Not assigned to any project": "No asignado a ningún proyecto",
        "on file": "en archivo", "Add Employee": "Agregar Empleado",
        "Full Name": "Nombre Completo", "Badge / Employee ID": "Identificación",
        "Phone": "Teléfono", "Photo": "Foto",
        "OSHA Cards & IDs": "Tarjetas OSHA e IDs", "Add ID / OSHA Card": "Agregar ID / Tarjeta OSHA",
        "Save": "Guardar", "Cancel": "Cancelar", "Done": "Listo", "Close": "Cerrar",
        "Deactivate": "Desactivar", "Employee Details": "Detalles del Empleado",
        "Assigned Projects": "Proyectos Asignados", "Project Team": "Equipo del Proyecto",
        "employees assigned": "empleados asignados", "No Workers Assigned": "Sin Trabajadores Asignados",
        "Tap + Add to assign from the central hub": "Toca + para asignar desde el hub central",
        "Remove from Project?": "¿Eliminar del Proyecto?",
        "This only removes them from this project. They stay in the central hub.": "Esto solo los elimina de este proyecto. Permanecen en el hub central.",
        "Remove": "Eliminar", "available": "disponibles", "selected": "seleccionados",
        "Assign": "Asignar", "All employees are already assigned": "Todos los empleados ya están asignados",
        "Take Photo": "Tomar Foto", "Upload from Device": "Subir del Dispositivo",
        "Retake": "Repetir", "Use Photo": "Usar Foto", "Employee Photo": "Foto del Empleado",
        "Attendance": "Asistencia", "Check In": "Entrada", "Check Out": "Salida",
        "Signature": "Firma", "Skip": "Omitir", "Clear": "Limpiar",
        "On-site": "En sitio", "Off-site": "Fuera de sitio", "Remarks": "Observaciones",
        "Calendar": "Calendario", "List": "Lista", "Summary": "Resumen",
        "Export Center": "Centro de Exportación", "Incidents": "Incidentes",
        "RFIs": "RFIs", "records": "registros", "reports": "reportes", "requests": "solicitudes",
        "No history": "Sin historial", "Work Days": "Días Laborales",
        "Total Hours": "Horas Totales", "Avg Hrs/Day": "Prom Hrs/Día",
        "Employee Breakdown": "Desglose por Empleado", "days": "días",
        "Generate and share reports": "Generar y compartir reportes",
        "REPORT PERIOD": "PERÍODO DEL REPORTE",
        "Daily": "Diario", "Monthly": "Mensual", "Yearly": "Anual", "Custom": "Personalizado",
        "Select Date": "Seleccionar Fecha", "Select Month": "Seleccionar Mes", "Select Year": "Seleccionar Año",
        "From": "Desde", "To": "Hasta",
        "INCLUDE IN REPORT": "INCLUIR EN REPORTE",
        "Attendance Records": "Registros de Asistencia", "Incident Reports": "Reportes de Incidentes",
        "RFI Requests": "Solicitudes RFI", "Daily Work Logs": "Registros Diarios",
        "EXPORT FORMAT": "FORMATO DE EXPORTACIÓN",
        "Export Combined Report": "Exportar Reporte Combinado",
        "Attendance Only": "Solo Asistencia", "Incidents Only": "Solo Incidentes", "RFIs Only": "Solo RFIs",
        "Regular Hours Limit": "Límite de Horas Regulares", "Beyond this = overtime": "Más allá = horas extra",
        "Projects": "Proyectos", "Add Project": "Agregar Proyecto",
        "Subscription": "Suscripción", "Free Trial": "Prueba Gratuita",
        "14-day trial active": "Prueba de 14 días activa",
        "Plan": "Plan", "Trial Expires": "Vence la Prueba",
        "Workers Limit": "Límite de Trabajadores", "Projects Limit": "Límite de Proyectos",
        "Unlimited (Trial)": "Ilimitado (Prueba)", "Upgrade to Pro": "Actualizar a Pro",
        "Version": "Versión", "Built by": "Creado por", "Sign Out": "Cerrar Sesión",
        "Language": "Idioma", "Change Language": "Cambiar Idioma",
        "Edit Company": "Editar Empresa", "Create Project": "Crear Proyecto",
        "Edit Project": "Editar Proyecto", "Status": "Estado",
        "active": "activo", "paused": "pausado", "completed": "completado",
        "Project Manager": "Gerente de Proyecto",
        "Sign In": "Iniciar Sesión", "Email": "Correo Electrónico", "Password": "Contraseña",
        "Enter your email": "Ingrese su correo", "Enter your password": "Ingrese su contraseña",
        "Invalid email or password": "Correo o contraseña inválidos",
        "Work Performed": "Trabajo Realizado", "Weather": "Clima",
        "Delays / Issues": "Retrasos / Problemas", "Safety Notes": "Notas de Seguridad",
        "Materials Used": "Materiales Usados", "Equipment Used": "Equipo Utilizado",
        "Visitors on Site": "Visitantes en Sitio", "Photos": "Fotos",
        "Submit": "Enviar", "Submit Report": "Enviar Reporte", "Submit RFI": "Enviar RFI",
        "Type": "Tipo", "Severity": "Gravedad", "Description": "Descripción", "Witnesses": "Testigos",
        "Subject": "Asunto", "Category": "Categoría", "Priority": "Prioridad",
        "Requested From": "Solicitado a",
    ],
    .mandarin: [
        "NEXBILD ATTENDANCE": "NEXBILD 考勤",
        "Dashboard": "仪表板", "Employees": "员工", "History": "历史", "Settings": "设置",
        "Present": "出勤", "Pending": "待定", "Hours": "工时",
        "Take Attendance": "记录考勤", "Incident Report": "事故报告",
        "New RFI": "新建信息请求", "Daily Work Log": "每日工作日志",
        "Manage Team": "管理团队", "workers on this project": "名工人在此项目",
        "Today's Activity": "今日动态", "Select Project": "选择项目",
        "Switch Project": "切换项目", "workers": "工人",
        "Central Employee Hub": "员工中心", "Add": "添加",
        "Search employees...": "搜索员工...", "Name": "姓名", "Trade": "工种",
        "Date Added": "添加日期", "All": "全部",
        "No Employees": "暂无员工", "No Results": "无结果",
        "Tap + Add to create your first employee": "点击+添加您的第一位员工",
        "Not assigned to any project": "未分配到任何项目", "on file": "已存档",
        "Add Employee": "添加员工", "Full Name": "全名", "Badge / Employee ID": "工号",
        "Phone": "电话", "Photo": "照片", "OSHA Cards & IDs": "OSHA卡和证件",
        "Save": "保存", "Cancel": "取消", "Done": "完成", "Close": "关闭",
        "Deactivate": "停用", "Employee Details": "员工详情",
        "Assigned Projects": "已分配项目", "Project Team": "项目团队",
        "employees assigned": "名员工已分配", "No Workers Assigned": "暂无工人分配",
        "Remove from Project?": "从项目中移除？", "Remove": "移除",
        "available": "可用", "selected": "已选", "Assign": "分配",
        "Take Photo": "拍照", "Upload from Device": "从设备上传",
        "Attendance": "考勤", "Check In": "签到", "Check Out": "签退",
        "Signature": "签名", "Skip": "跳过", "Clear": "清除",
        "Calendar": "日历", "List": "列表", "Summary": "摘要",
        "Export Center": "导出中心", "Incidents": "事故", "RFIs": "信息请求",
        "records": "条记录", "reports": "份报告", "requests": "条请求",
        "Daily": "每日", "Monthly": "每月", "Yearly": "每年", "Custom": "自定义",
        "EXPORT FORMAT": "导出格式", "Export Combined Report": "导出综合报告",
        "Regular Hours Limit": "正常工时上限", "Beyond this = overtime": "超出部分为加班",
        "Projects": "项目", "Add Project": "添加项目",
        "Subscription": "订阅", "Free Trial": "免费试用",
        "Sign Out": "退出登录", "Language": "语言", "Change Language": "更改语言",
        "Sign In": "登录", "Email": "邮箱", "Password": "密码",
        "Submit": "提交", "Submit Report": "提交报告",
    ],
    .bengali: [
        "NEXBILD ATTENDANCE": "NEXBILD উপস্থিতি",
        "Dashboard": "ড্যাশবোর্ড", "Employees": "কর্মচারী", "History": "ইতিহাস", "Settings": "সেটিংস",
        "Present": "উপস্থিত", "Pending": "অপেক্ষমাণ", "Hours": "ঘণ্টা",
        "Take Attendance": "উপস্থিতি নিন", "Incident Report": "ঘটনা প্রতিবেদন",
        "New RFI": "নতুন RFI", "Daily Work Log": "দৈনিক কাজের লগ",
        "Manage Team": "দল পরিচালনা", "workers on this project": "জন কর্মী এই প্রকল্পে",
        "Today's Activity": "আজকের কার্যকলাপ", "Select Project": "প্রকল্প নির্বাচন",
        "Central Employee Hub": "কেন্দ্রীয় কর্মচারী হাব", "Add": "যোগ করুন",
        "Search employees...": "কর্মচারী খুঁজুন...", "Name": "নাম", "Trade": "পেশা",
        "Add Employee": "কর্মচারী যোগ করুন", "Save": "সংরক্ষণ", "Cancel": "বাতিল",
        "Sign Out": "লগ আউট", "Language": "ভাষা", "Change Language": "ভাষা পরিবর্তন",
        "Sign In": "সাইন ইন", "Email": "ইমেইল", "Password": "পাসওয়ার্ড",
        "Submit": "জমা দিন", "Projects": "প্রকল্প",
    ],
    .arabic: [
        "NEXBILD ATTENDANCE": "NEXBILD الحضور",
        "Dashboard": "لوحة القيادة", "Employees": "الموظفون", "History": "السجل", "Settings": "الإعدادات",
        "Present": "حاضر", "Pending": "معلق", "Hours": "ساعات",
        "Take Attendance": "تسجيل الحضور", "Incident Report": "تقرير الحادث",
        "New RFI": "طلب معلومات جديد", "Daily Work Log": "سجل العمل اليومي",
        "Manage Team": "إدارة الفريق", "workers on this project": "عمال في هذا المشروع",
        "Today's Activity": "نشاط اليوم", "Select Project": "اختر المشروع",
        "Central Employee Hub": "مركز الموظفين", "Add": "إضافة",
        "Search employees...": "...البحث عن موظفين", "Name": "الاسم", "Trade": "المهنة",
        "Add Employee": "إضافة موظف", "Save": "حفظ", "Cancel": "إلغاء",
        "Sign Out": "تسجيل الخروج", "Language": "اللغة", "Change Language": "تغيير اللغة",
        "Sign In": "تسجيل الدخول", "Email": "البريد الإلكتروني", "Password": "كلمة المرور",
        "Submit": "إرسال", "Projects": "المشاريع",
    ],
    .hindi: [
        "NEXBILD ATTENDANCE": "NEXBILD उपस्थिति",
        "Dashboard": "डैशबोर्ड", "Employees": "कर्मचारी", "History": "इतिहास", "Settings": "सेटिंग्स",
        "Present": "उपस्थित", "Pending": "लंबित", "Hours": "घंटे",
        "Take Attendance": "उपस्थिति लें", "Incident Report": "घटना रिपोर्ट",
        "New RFI": "नया RFI", "Daily Work Log": "दैनिक कार्य लॉग",
        "Manage Team": "टीम प्रबंधन", "workers on this project": "इस प्रोजेक्ट में कर्मचारी",
        "Today's Activity": "आज की गतिविधि", "Select Project": "प्रोजेक्ट चुनें",
        "Central Employee Hub": "केंद्रीय कर्मचारी हब", "Add": "जोड़ें",
        "Search employees...": "कर्मचारी खोजें...", "Name": "नाम", "Trade": "व्यापार",
        "Add Employee": "कर्मचारी जोड़ें", "Save": "सहेजें", "Cancel": "रद्द करें",
        "Sign Out": "साइन आउट", "Language": "भाषा", "Change Language": "भाषा बदलें",
        "Sign In": "साइन इन", "Email": "ईमेल", "Password": "पासवर्ड",
        "Submit": "जमा करें", "Projects": "प्रोजेक्ट",
    ],
]
