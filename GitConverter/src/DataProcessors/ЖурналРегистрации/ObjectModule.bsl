#Region Public

Function TransactionStatusValueByName(Name) Export
	
	Var EnumStruc;
	
	EnumStruc = New Structure;
	EnumStruc.Insert("Committed", EventLogEntryTransactionStatus.Committed);
	EnumStruc.Insert("Зафиксирована", EventLogEntryTransactionStatus.Committed);
	EnumStruc.Insert("Unfinished", EventLogEntryTransactionStatus.Unfinished);
	EnumStruc.Insert("НеЗавершена", EventLogEntryTransactionStatus.Unfinished);
	EnumStruc.Insert("NotApplicable", EventLogEntryTransactionStatus.NotApplicable);
	EnumStruc.Insert("НетТранзакции", EventLogEntryTransactionStatus.NotApplicable);
	EnumStruc.Insert("RolledBack", EventLogEntryTransactionStatus.RolledBack);
	EnumStruc.Insert("Отменена", EventLogEntryTransactionStatus.RolledBack);
	
	If IsBlankString(Name) Then
		Return EventLogEntryTransactionStatus.NotApplicable;	
	Else
		Return EnumStruc[Name];
	EndIf;
	
EndFunction

Function EventLogLevelValueByName(Name) Export
	
	Var EnumStruc;
	
	EnumStruc = New Structure;
	EnumStruc.Insert("Information", EventLogLevel.Information);
	EnumStruc.Insert("Информация", EventLogLevel.Information);
	EnumStruc.Insert("Error", EventLogLevel.Error);
	EnumStruc.Insert("Ошибка", EventLogLevel.Error);
	EnumStruc.Insert("Warning", EventLogLevel.Warning);
	EnumStruc.Insert("Предупреждение", EventLogLevel.Warning);
	EnumStruc.Insert("Note", EventLogLevel.Note);
	EnumStruc.Insert("Примечание", EventLogLevel.Note);
	
	Return EnumStruc[Name];
	
EndFunction

Function GetSpecialEventsName() Export 
	Return SpecialEventsNameInArray();
EndFunction

Function GetDBUserName(UserUID, LogUserName, ForFilter = False, DBUserNames = Undefined) Export
	
	Var DBUserName, EmptyUUID, DBUser;
	
	DBUserName = "Unknown";
	
	SetPrivilegedMode(True);
	EmptyUUID = New UUID("00000000-0000-0000-0000-000000000000");
	DBUser = Undefined;
	
	If UserUID <> Undefined And DBUserNames <> Undefined Then
		DBUser = DBUserNames.Get(UserUID);
	EndIf;
	
	If DBUser = Undefined Then
		DBUser = InfoBaseUsers.FindByUUID(UserUID);
		If DBUser <> Undefined And DBUserNames <> Undefined Then
			DBUserNames.Insert(DBUser.UUID, DBUser.Name);
		EndIf;		
	EndIf;
	
	SetPrivilegedMode(False);
	If (UserUID = Undefined OR UserUID = EmptyUUID) AND IsBlankString(LogUserName) Then
		DBUserName = "<" + NStr("ru = 'Неопределен'; SYS = 'Processing.UserNotDefined'", "ru") + ">";
	ElsIf DBUser = Undefined AND Not IsBlankString(LogUserName) Then
		DBUserName = LogUserName + " <" + NStr("ru = 'не найден'; SYS = 'Processing.UserRemoved'", "ru") + ">";
	ElsIf  DBUser <> Undefined AND Not IsBlankString(LogUserName) Then
		DBUserName = LogUserName;
	ElsIf IsBlankString(LogUserName) Then
		If ForFilter Then
			DBUserName = "<" + NStr("ru = 'Пользователь не задан'; SYS = 'Processing.DefaultUser'", "ru") + ">";
		Else
			DBUserName = "";
		EndIf;
	Else
		If ForFilter Then
			DBUserName = "<" + NStr("ru = 'Неопределен'; SYS = 'Processing.UserNotDetected'", "ru") + "> " + String(UserUID);
		Else
			DBUserName = "<" + NStr("ru = 'Неопределен'; SYS = 'Processing.UserNotDefined'", "ru") + ">";
		EndIf;
	EndIf;
	Return DBUserName;
	
EndFunction

// This function return extreme rigth part of stirng
Function GetNameFromFullName(FullName, Delimiter = ".") Export
	
	Var WorkString;
	
	WorkString = StrReplace(FullName, Delimiter, Chars.LF);
	Return StrGetLine(WorkString, StrLineCount(WorkString));
	
EndFunction

Function ConvertArrayToString(PresentationArray, Delimiter = ",") Export
	
	Var Result, PresentationItem;
	
	Result = "";
	For Each PresentationItem In PresentationArray Do
		
		Result = Result + ?(IsBlankString(Result), "", Delimiter + " ") + PresentationItem;
		
	EndDo;
	
	Return Result;
	
EndFunction

Function ConvertStructureKeyToEn(DataStructure) Export
	Return ConvertStructureKeyByDirection(DataStructure, "ru-en");	
EndFunction   

Function ConvertStructureKeyToRu(DataStructure) Export
	Return ConvertStructureKeyByDirection(DataStructure, "en-ru");	
EndFunction

Function CopyOf(Source, ConvertNames = False) Export
	
	Var SourceType, Result, Item;
	
	SourceType = TypeOf(Source);
	Result = Source;
	// make copy of source object
	If SourceType = Type("Array") Then
		Result = New Array;
		For Each Item In Source Do
			Result.Add(CopyOf(Item));
		EndDo;
	ElsIf SourceType = Type("Structure") Then
		If ConvertNames Then
			Result = ConvertStructureKeyToEn(Source);
		Else
			Result = New Structure;
			For Each Item In Source Do
				Result.Insert(Item.Key, CopyOf(Item.Value));
			EndDo;
		EndIf;
	ElsIf SourceType = Type("Map") Then
		Result = New Map;
		For Each Item In Source Do
			If ConvertNames Then
				Result.Insert(TermRu2En(Item.Key), CopyOf(Item.Value));
			Else
				Result.Insert(Item.Key, CopyOf(Item.Value));
			EndIf;
		EndDo;
	ElsIf SourceType = Type("ValueTable") Then
		Result = Source.Copy();
		If ConvertNames Then
			For Each Column In Result.Columns Do
				Column.Name = TermRu2En(Column.Name);
			EndDo;
		EndIf;
	ElsIf SourceType = Type("ValueList") Then
		Result = New ValueList;
		For Each Item In Source Do
			Result.Add(CopyOf(Item.Value), Item.Presentation, Item.Check, Item.Picture);
		EndDo;
	EndIf;
	
	Return Result;
EndFunction

// Set filter item value into common info structure
Procedure SetFilterItems(CommonFilterInfoAddr, FilterItemsStructure) Export
	
	Var CommonFilterInfo, FilterItem;
	
	CommonFilterInfo = GetFromTempStorage(CommonFilterInfoAddr);
	If FilterItemsStructure.Count() = 0 Then
		CommonFilterInfo.FilterData.Clear();
	Else
		For Each FilterItem In FilterItemsStructure Do
			If FilterItem.Value = "Delete" Then
				CommonFilterInfo.FilterData.Delete(FilterItem.Key);
			Else
				CommonFilterInfo.FilterData.Insert(FilterItem.Key, FilterItem.Value);
			EndIf;
		EndDo;
	EndIf;
	PutToTempStorage(CommonFilterInfoAddr);
	
EndProcedure

// Get filter item value from common info structure
Function GetFilterItems(CommonFilterInfoAddr, FilterNamesArray) Export

	Var CommonFilterInfo, ResultStructure, FilterItem, ItemValue;

	CommonFilterInfo = GetFromTempStorage(CommonFilterInfoAddr);
	ResultStructure = New Structure;
	For Each FilterName In FilterNamesArray Do

		ItemValue = Undefined;
		CommonFilterInfo.FilterData.Property(FilterName, ItemValue);
		ResultStructure.Insert(FilterName, ItemValue);

	EndDo;

	Return ResultStructure;

EndFunction

#Region Terms

Function TermRu2En(Term) Export 
	Return TermRu2EnInternal(Term);
EndFunction

Function TermEn2Ru(Term) Export 
	Return TermEn2RuInternal(Term);
EndFunction

#EndRegion 

#Region Presentation

Function GetColumnPresentation(ColumnName) Export 
	
	Var Names, NewTerm;
	
	Names = New Structure;
	Names.Insert("User", NStr("ru='Пользователь'; sys='EventLog.Column.Presentation.User'", "ru"));
	Names.Insert("Computer", NStr("ru='Компьютер'; sys='EventLog.Column.Presentation.Computer'", "ru"));
	Names.Insert("ApplicationName", NStr("ru='Приложения'; sys='EventLog.Column.Presentation.ApplicationName'", "ru"));
	Names.Insert("Event", NStr("ru='События'; sys='EventLog.Column.Presentation.Event'", "ru"));
	Names.Insert("Metadata", NStr("ru='Метаданные'; sys='EventLog.Column.Presentation.Metadata'", "ru"));
	Names.Insert("ServerName", NStr("ru='Рабочий сервер'; sys='EventLog.Column.Presentation.ServerName'", "ru"));
	Names.Insert("Port", NStr("ru='Основной IP порт'; sys='EventLog.Column.Presentation.Port'", "ru"));
	Names.Insert("SyncPort", NStr("ru='Вспомогательный IP порт'; sys='EventLog.Column.Presentation.SyncPort'", "ru"));
	Names.Insert("Level", NStr("ru='Важность'; sys='EventLog.Column.Presentation.Level'", "ru"));
	Names.Insert("Comment", NStr("ru='Комментарий'; sys='EventLog.Column.Presentation.Comment'", "ru"));
	Names.Insert("Data", NStr("ru='Данные'; sys='EventLog.Column.Presentation.Data'", "ru"));
	Names.Insert("DataPresentation", NStr("ru='Представление'; sys='EventLog.Column.Presentation.DataPresentation'", "ru"));
	Names.Insert("TransactionStatus", NStr("ru='Статус транзакции'; sys='EventLog.Column.Presentation.TransactionStatus'", "ru"));
	Names.Insert("TransactionID", NStr("ru='Транзакция'; sys='EventLog.Column.Presentation.TransactionID'", "ru"));
	Names.Insert("Session", NStr("ru='Сеанс'; sys='EventLog.Column.Presentation.Session'", "ru"));
	Names.Insert("SessionDataSeparation", NStr("ru='Разделение данных сеанса'; sys='EventLog.Column.Presentation.SessionDataSeparation'", "ru"));
	
	If Names.Property(ColumnName) Then
		Presentation = Names[ColumnName];
	Else
		Presentation = "";
	EndIf;
	return Presentation;
	
EndFunction

Function GetSpecialEventPresentation(Event, ExtraData) Export
	Return GetSpecialEventPresentationInternal(Event, ExtraData);	
EndFunction

Function GetRolePresentation(RoleArray) Export
	
	Var Presentation, Role, Name, RolePresent;
	
	Presentation = "";
	For Each Role In RoleArray Do
	
		Name = GetNameFromFullName(Role);
		RolePresent = GetPresentationFromFullName("Roles", Role);
		If IsBlankString(RolePresent) Then
			
			RolePresent = String(Name) + " <" + NStr("ru = 'Удалена'; SYS = 'Processing.RoleRemoved'", "ru") + ">";
			
		EndIf;
		Presentation = Presentation + ?(IsBlankString(Presentation), "", ", ") + RolePresent;
	
	EndDo;
	
	Return Presentation;
	
EndFunction

Function GetKeyPresentation(Key) Export
    Return GetKeyPresentationInternal(Key);
EndFunction

Function GetActionPresentation(Val Action) Export
	
	Var Presentation;
	
	Action = Lower(Action);
	Presentation = "<unknown>";
	If Action = "read" OR Action = "чтение" Then
		Presentation = NStr("ru = 'Чтение'; sys = 'EventLog.Action.Read'", "ru");
	ElsIf Action = "update" OR Action = "изменение" Then
		Presentation = NStr("ru = 'Изменение'; sys = 'EventLog.Action.Update'", "ru");
	ElsIf Action = "insert" OR Action = "добавление" Then
		Presentation = NStr("ru = 'Добавление'; sys = 'EventLog.Action.Insert'", "ru");
	ElsIf Action = "delete" OR Action = "удаление" Then
		Presentation = NStr("ru = 'Удаление'; sys = 'EventLog.Action.Delete'", "ru");
	ElsIf Action = "write" OR Action = "запись" Then
		Presentation = NStr("ru = 'Запись'; sys = 'EventLog.Action.Write'", "ru");
	EndIf;
	Return Presentation;
	
EndFunction

Function GetDebugTargetTypePresentation(Val DebugTargetType) Export

	Var Presentation;

	DebugTargetType = Lower(DebugTargetType);
	Presentation = "<unknown>";

	If DebugTargetType = "thickclient" OR DebugTargetType = "толстыйклиент" Then
		Presentation = NStr("ru = 'Толстый клиент'; sys = 'EventLog.DebugTargetType.ThickClient'", "ru");
	ElsIf DebugTargetType = "server" OR DebugTargetType = "сервер" Then
		Presentation = NStr("ru = 'Сервер'; sys = 'EventLog.DebugTargetType.Server'", "ru");
	ElsIf DebugTargetType = "comconnector" OR DebugTargetType = "comсоединение" Then
		Presentation = NStr("ru = 'COM-соединение'; sys = 'EventLog.DebugTargetType.COMConnector'", "ru");
	ElsIf DebugTargetType = "webservice" OR DebugTargetType = "webсервис" Then
		Presentation = NStr("ru = 'Web-сервис'; sys = 'EventLog.DebugTargetType.WebService'", "ru");
	ElsIf DebugTargetType = "backgroundjob" OR DebugTargetType = "фоновоезадание" Then
		Presentation = NStr("ru = 'Фоновое задание'; sys = 'EventLog.DebugTargetType.BackgroundJob'", "ru");
	ElsIf DebugTargetType = "filevariantbackgroundjob" OR DebugTargetType = "фоновоезаданиефайловоговарианта" Then
		Presentation = NStr("ru = 'Фоновое задание (файловый вариант)'; sys = 'EventLog.DebugTargetType.FileVariantBackgroundJob'", "ru");
	ElsIf DebugTargetType = "thinclient" OR DebugTargetType = "тонкийклиент" Then
		Presentation = NStr("ru = 'Тонкий клиент'; sys = 'EventLog.DebugTargetType.ThinClient'", "ru");
	ElsIf DebugTargetType = "filevariantserverside" OR DebugTargetType = "сервернаясторонафайловоговарианта" Then
		Presentation = NStr("ru = 'Сервер (файловый вариант)'; sys = 'EventLog.DebugTargetType.FileVariantServerSide'", "ru");
	ElsIf DebugTargetType = "webclient" OR DebugTargetType = "webклиент" Then
		Presentation = NStr("ru = 'Веб-клиент'; sys = 'EventLog.DebugTargetType.WebClient'", "ru");
	ElsIf DebugTargetType = "httpservice" OR DebugTargetType = "httpсервис" Then
		Presentation = NStr("ru = 'HTTP-сервис'; sys = 'EventLog.DebugTargetType.HTTPService'", "ru");
	ElsIf DebugTargetType = "standardodatainterface" OR DebugTargetType = "стандартныйинтерфейсodata" Then
		Presentation = NStr("ru = 'Стандартный интерфейс OData'; sys = 'EventLog.DebugTargetType.StandardODataInterface'", "ru");
	ElsIf DebugTargetType = "mobileapplicationclient" OR DebugTargetType = "клиентмобильногоприложения" Then
		Presentation = NStr("ru = 'Клиент (мобильное приложение)'; sys = 'EventLog.DebugTargetType.MobileApplicationClient'", "ru");
	ElsIf DebugTargetType = "mobileapplicationserverside" OR DebugTargetType = "сервернаясторонамобильногоприложения" Then
		Presentation = NStr("ru = 'Сервер (мобильное приложение)'; sys = 'EventLog.DebugTargetType.MobileApplicationServerSide'", "ru");
	ElsIf DebugTargetType = "mobileapplicationjob" OR DebugTargetType = "фоновоезаданиемобильногоприложения" Then
		Presentation = NStr("ru = 'Фоновое задание (мобильное приложение)'; sys = 'EventLog.DebugTargetType.MobileApplicationJob'", "ru");
	ElsIf DebugTargetType = "mobileclient" OR DebugTargetType = "мобильныйклиент" Then
		Presentation = NStr("ru = 'Мобильный клиент'; sys = 'EventLog.DebugTargetType.MobileClient'", "ru");
	ElsIf DebugTargetType = "standaloneserver" OR DebugTargetType = "автономныйсервер" Then
		Presentation = NStr("ru = 'Автономный сервер (мобильный клиент с автономным режимом)'; sys = 'EventLog.DebugTargetType.StandaloneServer'", "ru");
	EndIf;
	Return Presentation;

EndFunction

Function GetAccessControlObjectPresentation(Val Object) Export
	
	Var Presentation;
	
	Presentation = "<unknown>";
	If Object = "DBConfig" OR Object = "КонфигурациияБазыДанных" Then
		Presentation = NStr("ru = 'Конфигурация базы данных'; sys = 'EventLog.AccessControlObject.DatabaseConfiguration'", "ru");
	ElsIf Object = "InfoBaseUsers" OR Object = "ПользователиИнформационнойБазы" Then
		Presentation = NStr("ru = 'Пользователи информационной базы'; sys = 'EventLog.AccessControlObject.InfobaseUsers'", "ru");
	ElsIf Object = "ActiveUserList" OR Object = "СписокАктивныхПользователей" Then
		Presentation = NStr("ru = 'Список активных пользователей'; sys = 'EventLog.AccessControlObject.ActiveUsersList'", "ru");
	ElsIf Object = "InfoBase" OR Object = "ИнформационнаяБаза" Then
		Presentation = NStr("ru = 'Информационная база'; sys = 'EventLog.AccessControlObject.Infobase'", "ru");
	ElsIf Object = "EventLogRecords" OR Object = "ЗаписиЖурналаРегистрации" Then
		Presentation = NStr("ru = 'Записи журнала регистрации'; sys = 'EventLog.AccessControlObject.EventLogRecords'", "ru");
	ElsIf Object = "EventLogSettings" OR Object = "НастройкиЖурналаРегистрации" Then
		Presentation = NStr("ru = 'Настройки журнала регистрации'; sys = 'EventLog.AccessControlObject.EventLogSettings'", "ru");
	ElsIf Object = "InfoBaseParameters" OR Object = "ПараметрыИнформационнойБазы" Then
		Presentation = NStr("ru = 'Параметры информационной базы'; sys = 'EventLog.AccessControlObject.InfobaseSettings'", "ru");
	ElsIf Object = "AdditionalAuthenticationSettings" OR Object = "ДополнительныеНастройкиАутентификации" Then
		Presentation = NStr("ru = 'Дополнительные настройки аутентификации'; sys = 'EventLog.AccessControlObject.AdditionalAuthenticationSettings'", "ru");			
	ElsIf Object = "UserPasswordPolicies" OR Object = "ПолитикиПаролейПользователей" Then
		Presentation = NStr("ru = 'Политики паролей пользователей'; sys = 'EventLog.AccessControlObject.UserPasswordPolicies'", "ru");
	EndIf;
	Return Presentation;
	
EndFunction

Function GetPresentationFromFullName(ClassName, FullName) Export
	
	Var Name, Object;
	
	Name = GetNameFromFullName(FullName);
	If IsBlankString(Name) Then
		Return "";
	EndIf;
	Object = Metadata[ClassName].Find(Name);
	If Object = Undefined Then
		Return "";
	Else
		Return Object.Presentation();
	EndIf;
	
EndFunction

#EndRegion 

#EndRegion        

#Region Private

Function ConvertStructureKeyByDirection(DataStructure, Direction = "ru-en")
	
	NewStructure = New Structure;
	
	For Each Item In DataStructure Do
		
		If Direction = "ru-en" Then
			NewKey = TermRu2En(Item.Key);
		ElsIf Direction = "en-ru" Then
			NewKey = TermEn2Ru(Item.Key);
		Else 
			Raise NStr("ru='Произошла внутренняя ошибка'; sys='ЖурналРегистрации.InternalError'", "ru")
		EndIf;      
		
		NewStructure.Insert(NewKey, Item.Value);
		
	EndDo;
	
	Return NewStructure;
	
EndFunction

Function TermFromDictionaryByName(Term, Dictionary) 
	
	If Dictionary.Property(Term) Then
		NewTerm = Dictionary[Term];
	Else
		NewTerm = Term;
	EndIf;
	
	Return NewTerm;

EndFunction

#Region Presentation

Function GetKeyPresentationInternal(Key)
	Return TermFromDictionaryByName(Key, DictionaryKeyPresentation());
EndFunction

#Region SpecialEvent 

Function GetSpecialEventPresentationInternal(Event, ExtraData)
	
	SpecialEvents = GetSpecialEventsName();
	// "ExtraData" not specified
	If ExtraData = Undefined Then
		Return "";
	EndIf;
	
	// property "Data" not specified in "ExtraData" structure
	If Not ExtraData.Property("Data") Then
		Return "";
	EndIf;
	
	// normal processing
	EventData = ExtraData.Data;
	MultiDot = ", ...";
	Result = "";
	If Event = SpecialEvents[0] OR Event = SpecialEvents[1] Then // auth
		If EventData.Property("Name") Then
			Result = GetKeyPresentation("Name") + ": " + EventData.Name;
		Else
			Result = GetKeyPresentation("OSUser") + ": " + EventData.OSUser;
		EndIf;
		If EventData.Count() <> 1 Then
			Result = Result + MultiDot;
		EndIf;
	ElsIf Event = SpecialEvents[2] OR Event = SpecialEvents[3] Then // access, access denied
		Result = "";
		If EventData.Property("AccessObject") Then
			Result = GetKeyPresentation("AccessObject") + ": " + GetAccessControlObjectPresentation(EventData.AccessObject);
		ElsIf EventData.Property("Right") Then
			Result = GetKeyPresentation("Right") + ": " + RightPresentation(EventData.Right);		
		ElsIf EventData.Property("Action") Then
			Result = GetKeyPresentation("Action") + ": " + GetActionPresentation(EventData.Action) + MultiDot;
		EndIf;
		If EventData.Count() <> 1 Then
			Result = Result + MultiDot;
		EndIf;
	ElsIf IsASpecialEventWitnPresentationAsEllipsis(Event) Then
		Result = "...";
	ElsIf Event = SpecialEvents[4] OR Event = SpecialEvents[5] OR Event = SpecialEvents[6] Then // action with users
		Result = GetKeyPresentation("Name") + ": " + EventData.Name;
		If EventData.Count() <> 1 Then
			Result = Result + MultiDot;
		EndIf;          
	ElsIf Event = SpecialEvents[44] OR Event = SpecialEvents[46] OR Event = SpecialEvents[48] Then // action with user password policies
		Result = GetKeyPresentation("Name") + ": " + EventData.Name;
		If EventData.Count() <> 1 Then
			Result = Result + MultiDot;
		EndIf;
	ElsIf IsAActionWithExtention(Event) Then // action with configuration extension
		Result = GetKeyPresentation("Name") + ": " + EventData.Name + MultiDot;
	ElsIf Event = SpecialEvents[30] Then 
		Result = GetKeyPresentation("ExternalIntegrationServiceAddress") + ": " + EventData.ExternalIntegrationServiceAddress + MultiDot;
	ElsIf Event = SpecialEvents[31] Then 
		Result = GetKeyPresentation("Active") + ": " + String(EventData.Active);
	ElsIf Event = SpecialEvents[41] OR Event = SpecialEvents[42] OR Event = SpecialEvents[43] OR Event = SpecialEvents[51] Then // Debug
		If EventData.Property("DebugServerUser") Then
			Result = GetKeyPresentation("DebugServerUser") + ": " + EventData.DebugServerUser  + MultiDot;
		EndIf;
	EndIf;

	Return Result;
	
EndFunction

Function IsASpecialEventWitnPresentationAsEllipsis(Event) 
	
	TargetSpecialEvent = New Array(); 
	TargetSpecialEvent.Add("_$Data$_.SetPredefinedDataInitialization"); //  установка инициализации предопределенных данных
	TargetSpecialEvent.Add("_$Data$_.PredefinedDataInitialization"); //  инициализация предопределенных данных
	TargetSpecialEvent.Add("_$Data$_.NewPredefinedData"); // добавление предопределенных данных
	TargetSpecialEvent.Add("_$Data$_.UpdatePredefinedData"); //  изменение предопределенных данных
	TargetSpecialEvent.Add("_$Data$_.DeletePredefinedData"); //  удаление преодопределенных данных
	TargetSpecialEvent.Add("_$Data$_.PredefinedDataUpdate"); //  обновление предопределенных данных

	TargetSpecialEvent.Add("_$InfoBase$_.EventLogReduce"); //  Информационная база. Сокращение журнала регистрации
	TargetSpecialEvent.Add("_$InfoBase$_.EventLogReduceError"); //  Информационная база. Ошибка сокращения журнала регистрации
	TargetSpecialEvent.Add("_$InfoBase$_.EventLogSettingsUpdate"); //  Информационная база. Изменение параметров журнала регистрации
	TargetSpecialEvent.Add("_$InfoBase$_.EventLogSettingsUpdateError"); //  Информационная база. Ошибка изменения параметров журнала регистрации
	TargetSpecialEvent.Add("_$InfoBase$_.InfoBaseAdmParamsUpdate"); //  Информационная база. Изменение параметров информационной базы (устаревшее
	TargetSpecialEvent.Add("_$InfoBase$_.InfoBaseAdmParamsUpdateError"); // Информационная база. Ошибка изменения параметров информационной базы (устаревшее)
	
	TargetSpecialEvent.Add("_$InfoBase$_.ParametersUpdate"); // Информационная база. Изменение параметров информационной базы
	TargetSpecialEvent.Add("_$InfoBase$_.ParametersUpdateError"); //  Информационная база. Ошибка изменения параметров информационной базы
	
	TargetSpecialEvent.Add("_$InfoBase$_.AdditionalAuthenticationSettingsUpdate"); //  Изменение дополнительных настроек аутентификации
	TargetSpecialEvent.Add("_$InfoBase$_.AdditionalAuthenticationSettingsUpdateError"); // Изменение дополнительных настроек аутентификации
	
	TargetSpecialEvent.Add("_$InfoBase$_.AdministrationParametersChange"); // Информационная база. Изменение административных параметров
    TargetSpecialEvent.Add("_$InfoBase$_.RoleUpdate"); //  Информационная база. Изменение роли
	TargetSpecialEvent.Add("_$User$_.PermissionChange"); // Пользователи. Изменение прав доступа
	TargetSpecialEvent.Add("_$InfoBase$_.SessionLockChange"); //  Информационная база. Изменение блокировки начала сеансов
	TargetSpecialEvent.Add("_$InfoBase$_.SessionLockChangeError"); //  Информационная база. Ошибка изменения блокировки начала сеансов
	TargetSpecialEvent.Add("_$InfoBase$_.RegionalSettingsChange"); //  Информационная база. Изменение блокировки начала сеансов
	TargetSpecialEvent.Add("_$InfoBase$_.RegionalSettingsChangeError"); // Информационная база. Ошибка изменения блокировки начала сеансов 
	
	TargetSpecialEvent.Add("_$InfoBase$_.ConfigUpdate"); // Информационная база. Изменение конфигурации
	TargetSpecialEvent.Add("_$InfoBase$_.ConfigUpdateError"); //  Информационная база. Ошибка изменения конфигурации
    TargetSpecialEvent.Add("_$InfoBase$_.DBConfigUpdate"); // Информационная база. Изменение конфигурации базы данных
	TargetSpecialEvent.Add("_$InfoBase$_.DBConfigUpdateError"); // Информационная база. Ошибка обновления конфигурации базы данных
	TargetSpecialEvent.Add("_$InfoBase$_.DBConfigBackgroundUpdateError"); // Информационная база. Ошибка фонового изменения конфигурации базы данных
	
	TargetSpecialEvent.Add("_$Session$_.ExternalDataProcessorConnect"); // Сеанс. Подключение внешней обработки
	TargetSpecialEvent.Add("_$Session$_.ExternalDataProcessorConnectError"); // Сеанс. Ошибка подключения внешней обработки
    TargetSpecialEvent.Add("_$Session$_.ExternalReportConnect"); // Сеанс. Подключение внешнего отчета
	TargetSpecialEvent.Add("_$Session$_.ExternalReportConnectError"); // Сеанс. Ошибка подключения внешнего отчета	
	
	TargetSpecialEvent.Add("_$Session$_.AddInAttach"); // Сеанс. Подключение внешней компоненты
	TargetSpecialEvent.Add("_$Session$_.AddInAttachError"); // Сеанс. Ошибка подключения внешней компоненты
    TargetSpecialEvent.Add("_$InfoBase$_.ExclusiveModeChange"); // Сеанс. Подключение внешнего отчета
	TargetSpecialEvent.Add("_$InfoBase$_.ExclusiveModeChangeError"); // Сеанс. Ошибка подключения внешнего отчета
	
	TargetSpecialEvent.Add("_$InfoBase$_.SecurityProfileChange"); // Информационная база. Изменение профиля безопасности
	
	Return Not TargetSpecialEvent.Find(Event) = Undefined;
	
EndFunction	

Function IsAActionWithExtention(Event)
	
	ActionsWithExtention = New Array();
	ActionsWithExtention.Add("_$Session$_.ConfigExtensionApplyError");
	ActionsWithExtention.Add("_$InfoBase$_.ConfigExtensionUpdate");
	ActionsWithExtention.Add("_$InfoBase$_.DBConfigExtensionUpdate");	
	ActionsWithExtention.Add("_$InfoBase$_.DBConfigExtensionUpdateError");
	ActionsWithExtention.Add("_$InfoBase$_.ConfigExtensionUpdateError");
	ActionsWithExtention.Add("_$InfoBase$_.DBConfigExtensionInsert"); 
	ActionsWithExtention.Add("_$InfoBase$_.DBConfigExtensionInsertError"); 
	ActionsWithExtention.Add("_$InfoBase$_.DBConfigExtensionDelete"); 
	ActionsWithExtention.Add("_$InfoBase$_.DBConfigExtensionDeleteError");  
		
	Return Not ActionsWithExtention.Find(Event) = Undefined;  
	
EndFunction

#EndRegion

#EndRegion 

#Region Terms

Function TermRu2EnInternal(Term) 
	Return TermFromDictionaryByName(Term, DictionaryTermRu2En());	
EndFunction

Function TermEn2RuInternal(Term) 
	Return TermFromDictionaryByName(Term, DictionaryTermEn2Ru());	
EndFunction

#EndRegion

#Region Dictionaries  

Function DictionaryKeyPresentation()
	
	Terms = New Structure;
	
	Terms.Insert("AccessObject", NStr("ru = 'Объект доступа'; sys = 'EventLog.Key.AccessObject'", "ru"));
	Terms.Insert("Right", NStr("ru = 'Право'; sys = 'EventLog.Key.Right'", "ru"));
	Terms.Insert("Object", NStr("ru = 'Объект'; sys = 'EventLog.Key.Object'", "ru"));
	Terms.Insert("Action", NStr("ru = 'Действие'; sys = 'EventLog.Key.Action'", "ru"));
	Terms.Insert("Objects", NStr("ru = 'Объекты'; sys = 'EventLog.Key.Objects'", "ru"));
	Terms.Insert("Data", NStr("ru = 'Данные'; sys = 'EventLog.Key.Data'", "ru"));
	Terms.Insert("User", NStr("ru = 'Пользователь'; sys = 'EventLog.Key.User'", "ru"));
	Terms.Insert("OSUser", NStr("ru = 'Пользователь ОС'; sys = 'EventLog.Key.OSUser'", "ru"));
	Terms.Insert("CurrentOSUser", NStr("ru = 'Текущий пользователь ОС'; sys = 'EventLog.Key.CurrentOSUser'", "ru"));
	Terms.Insert("OSAuthentication", NStr("ru = 'Аутентификация ОС'; sys = 'EventLog.Key.OSAuthentication'", "ru"));
	Terms.Insert("Name", NStr("ru = 'Имя'; sys = 'EventLog.Key.Name'", "ru"));
	Terms.Insert("StandardAuthentication", NStr("ru = 'Аутентификация 1С:Предприятия'; sys = 'EventLog.Key.StandardAuthentication'", "ru"));
	Terms.Insert("EmailAuthentication", NStr("ru = 'Аутентификация через электронную почту'; sys = 'EventLog.Key.EmailAuthentication'", "ru"));
	Terms.Insert("CannotChangePassword", NStr("ru = 'Запрещено изменять пароль'; sys = 'EventLog.Key.CannotChangePassword'", "ru"));
	Terms.Insert("CannotRecoveryPassword", NStr("ru = 'Запрещено восстанавливать пароль'; sys = 'EventLog.Key.CannotRecoveryPassword'", "ru"));
	Terms.Insert("Email", NStr("ru = 'Адрес электронной почты'; sys = 'EventLog.Key.Email'", "ru"));
	Terms.Insert("UserMatchingKeys", NStr("ru = 'Ключи сопоставления пользователя'; sys = 'EventLog.Key.UserMatchingKeys'", "ru"));
	Terms.Insert("PasswordPolicyName", NStr("ru = 'Имя политики паролей'; sys = 'EventLog.Key.PasswordPolicyName'", "ru"));
	Terms.Insert("PasswordSettingDate", NStr("ru = 'Дата установки пароля'; sys = 'EventLog.Key.PasswordSettingDate'", "ru"));
	Terms.Insert("DefaultInterface", NStr("ru = 'Основной интерфейс'; sys = 'EventLog.Key.DefaultInterface'", "ru"));
	Terms.Insert("PasswordChanged", NStr("ru = 'Пароль изменен'; sys = 'EventLog.Key.PasswordChanged'", "ru"));
	Terms.Insert("PasswordIsSet", NStr("ru = 'Пароль установлен'; sys = 'EventLog.Key.PasswordIsSet'", "ru"));
	Terms.Insert("ShowInList", NStr("ru = 'Показывать в списке выбора'; sys = 'EventLog.Key.ShowInList'", "ru"));
	Terms.Insert("FullName", NStr("ru = 'Полное имя'; sys = 'EventLog.Key.FullName'", "ru"));
	Terms.Insert("RunMode", NStr("ru = 'Режим запуска'; sys = 'EventLog.Key.RunMode'", "ru"));
	Terms.Insert("Roles", NStr("ru = 'Роли'; sys = 'EventLog.Key.Roles'", "ru"));
	Terms.Insert("Language", NStr("ru = 'Язык'; sys = 'EventLog.Key.Language'", "ru"));
	Terms.Insert("Version", NStr("ru = 'Версия'; sys = 'EventLog.Key.Version'", "ru"));
	Terms.Insert("PredefinedDataName", NStr("ru = 'Имя предопределенных данных'; sys = 'EventLog.Key.PredefinedDataName'", "ru"));
	Terms.Insert("NewPredefinedDataName", NStr("ru = 'Новое имя предопределенных данных'; sys = 'EventLog.Key.NewPredefinedDataName'", "ru"));
	Terms.Insert("OldPredefinedDataName", NStr("ru = 'Старое имя предопределенных данных'; sys = 'EventLog.Key.OldPredefinedDataName'", "ru"));
	Terms.Insert("ChangeType", NStr("ru = 'Вид изменения'; sys = 'EventLog.Key.ChangeType'", "ru"));
	Terms.Insert("Value", NStr("ru = 'Значение'; sys = 'EventLog.Key.Value'", "ru"));
	Terms.Insert("DataSeparation", NStr("ru = 'Разделение данных'; sys = 'EventLog.Key.DataSeparation'", "ru"));
	Terms.Insert("Reference", NStr("ru = 'Ссылка'; sys = 'EventLog.Key.Reference'", "ru"));
	Terms.Insert("OpenIDAuthentication", NStr("ru = 'Аутентификация OpenID'; sys = 'EventLog.Key.OpenIDAuthentication'", "ru"));
	Terms.Insert("OpenIDConnectAuthentication", NStr("ru = 'Аутентификация OpenID Connect'; sys = 'EventLog.Key.OpenIDConnectAuthentication'", "ru"));
	Terms.Insert("UnsafeOperationProtection", NStr("ru = 'Защита от опасных действий'; sys = 'EventLog.Key.InteractiveSecurity'", "ru"));
	Terms.Insert("AccessTokenAuthentication", NStr("ru = 'Аутентификация токеном доступа'; sys = 'EventLog.Key.AccessTokenAuthentication'", "ru"));
	Terms.Insert("QRCodeAuthentication", NStr("ru = 'Аутентификация QR кодом'; sys = 'EventLog.Key.QRCodeAuthentication'", "ru"));
	Terms.Insert("AccessTokenIssuer", NStr("ru = 'Эмитент токена доступа'; sys = 'EventLog.Key.AccessTokenIssuer'", "ru"));
	Terms.Insert("AccessTokenID", NStr("ru = 'Идентификатор токена доступа'; sys = 'EventLog.Key.AccessTokenID'", "ru"));
	Terms.Insert("Levels",  NStr("ru = 'Уровни событий журнала регистрации'; sys = 'EventLog.Key.Levels'", "ru"));
	Terms.Insert("SplitPeriod",  NStr("ru = 'Период разделения'; sys = 'EventLog.Key.SplitPeriod'", "ru"));
	Terms.Insert("EventLogFormat",  NStr("ru = 'Формат журнала регистрации'; sys = 'EventLog.Key.EventLogFormat'", "ru"));
	Terms.Insert("EventName",  NStr("ru = 'Имя события'; sys = 'EventLog.Key.EventName'", "ru"));
	Terms.Insert("EventIsLogged",  NStr("ru = 'Событие регистрируется'; sys = 'EventLog.Key.EventIsLogged'", "ru"));
	Terms.Insert("Date",  NStr("ru = 'Дата'; sys = 'EventLog.Key.Date'", "ru"));
	Terms.Insert("LockWaitTime",  NStr("ru = 'Время ожидания блокировки (в секундах)'; sys = 'EventLog.Key.LockWaitTime'", "ru"));
	Terms.Insert("UserPasswordMinLength",  NStr("ru = 'Минимальная длина паролей пользователей'; sys = 'EventLog.Key.UserPasswordMinLength'", "ru"));
	Terms.Insert("UserPasswordStrengthCheck",  NStr("ru = 'Проверка сложности паролей пользователей'; sys = 'EventLog.Key.UserPasswordStrengthCheck'", "ru"));
	Terms.Insert("UserPasswordMinAge",  NStr("ru = 'Минимальный срок действия паролей пользователей'; sys = 'EventLog.Key.UserPasswordMinAge'", "ru"));
	Terms.Insert("UserPasswordMaxAge",  NStr("ru = 'Максимальный срок действия паролей пользователей'; sys = 'EventLog.Key.UserPasswordMaxAge'", "ru"));
	Terms.Insert("UserPasswordReuseLimit",  NStr("ru = 'Ограничение повторения паролей пользователей среди последних'; sys = 'EventLog.Key.UserPasswordReuseLimit'", "ru"));
	Terms.Insert("UserPasswordHashAlgorithmType",  NStr("ru = 'Тип алгоритма хэширования пароля пользователей'; sys = 'EventLog.Key.UserPasswordHashAlgorithmType'", "ru"));
	Terms.Insert("PasswordDoesNotSatisfyRequirements", NStr("ru = 'Пароль не соответствует требованиям'; sys = 'EventLog.Key.PasswordDoesNotSatisfyRequirements'", "ru"));
	Terms.Insert("UserPasswordExpirationNotificationPeriod",  NStr("ru = 'Срок предупреждения об истечении срока действия паролей пользователей'; sys = 'EventLog.Key.UserPasswordExpirationNotificationPeriod'", "ru"));
	Terms.Insert("UserPasswordCompromiseCheck",  NStr("ru = 'Проверка раскрытия паролей пользователей'; sys = 'EventLog.Key.UserPasswordCompromiseCheck'", "ru"));
	Terms.Insert("ActionOnUserPasswordRequirementsViolationOnAuthentication",  NStr("ru = 'Действие при несоответствии паролей пользователей требованиям при аутентификации'; sys = 'EventLog.Key.ActionOnUserPasswordRequirementsViolationOnAuthentication'", "ru"));
	Terms.Insert("PasswordMinLength",  NStr("ru = 'Минимальная длина паролей'; sys = 'EventLog.Key.PasswordMinLength'", "ru"));
	Terms.Insert("PasswordStrengthCheck",  NStr("ru = 'Проверка сложности паролей'; sys = 'EventLog.Key.PasswordStrengthCheck'", "ru"));
	Terms.Insert("PasswordMinAge",  NStr("ru = 'Минимальный срок действия паролей'; sys = 'EventLog.Key.PasswordMinAge'", "ru"));
	Terms.Insert("PasswordMaxAge",  NStr("ru = 'Максимальный срок действия паролей'; sys = 'EventLog.Key.PasswordMaxAge'", "ru"));
	Terms.Insert("PasswordReuseLimit",  NStr("ru = 'Ограничение повторения паролей среди последних'; sys = 'EventLog.Key.PasswordReuseLimit'", "ru"));
	Terms.Insert("PasswordExpirationNotificationPeriod",  NStr("ru = 'Срок предупреждения об истечении срока действия паролей'; sys = 'EventLog.Key.PasswordExpirationNotificationPeriod'", "ru"));
	Terms.Insert("PasswordCompromiseCheck",  NStr("ru = 'Проверка раскрытия паролей'; sys = 'EventLog.Key.PasswordCompromiseCheck'", "ru"));
	Terms.Insert("ActionOnPasswordRequirementsViolationOnAuthentication",  NStr("ru = 'Действие при несоответствии паролей требованиям при аутентификации'; sys = 'EventLog.Key.ActionOnPasswordRequirementsViolationOnAuthentication'", "ru"));
	Terms.Insert("PassiveSessionHibernateTime",  NStr("ru = 'Время засыпания пассивного сеанса (в секундах)'; sys = 'EventLog.Key.PassiveSessionHibernateTime'", "ru"));
	Terms.Insert("HibernateSessionTerminateTime",  NStr("ru = 'Время завершения спящего сеанса (в секундах)'; sys = 'EventLog.Key.HibernateSessionTerminateTime'", "ru"));
	Terms.Insert("InactivityTimeForTerminateSessionNotification",  NStr("ru = 'Время предупреждения о завершении сеанса при бездействии (в секундах)'; sys = 'EventLog.Key.InactivityTimeForTerminateSessionNotification'", "ru"));
	Terms.Insert("InactivityTimeForTerminateSession",  NStr("ru = 'Время завершения сеанса при бездействии (в секундах)'; sys = 'EventLog.Key.InactivityTimeForTerminateSession'", "ru"));
	Terms.Insert("SecondAuthenticationFactorSettingsTemplateName", NStr("ru = 'Имя шаблона настройки второго фактора аутентификации'; sys = 'EventLog.Key.SecondFactorAuthenticationSettingsTemplateName'", "ru"));
	Terms.Insert("SecondAuthenticationFactorSettings", NStr("ru = 'Настройки второго фактора аутентификации'; sys = 'EventLog.Key.SecondFactorAuthenticationSettings'", "ru"));
	Terms.Insert("SecondAuthenticationFactorSettingsProcessing", NStr("ru = 'Обработка настроек второго фактора аутентификации'; sys = 'EventLog.Key.SecondFactorAuthenticationSettingsProcessingType'", "ru"));
	Terms.Insert("PasswordHashAlgorithmType", NStr("ru = 'Тип алгоритма хеширования пароля'; sys = 'EventLog.Key.PasswordHashAlgorithmType'", "ru"));
	Terms.Insert("ExternalIntegrationServiceAddress", NStr("ru = 'Адрес внешнего сервиса интеграции'; sys = 'EventLog.Key.ExternalIntegrationServiceAddress'", "ru"));
	Terms.Insert("ExternalIntegrationServiceUserName", NStr("ru = 'Имя пользователя внешнего сервиса интеграции'; sys = 'EventLog.Key.ExternalIntegrationServiceUserName'", "ru"));
	Terms.Insert("UserName", NStr("ru = 'Имя пользователя'; sys = 'EventLog.Key.UserName'", "ru"));
	Terms.Insert("ExternalIntegrationServiceUserPasswordChanged", NStr("ru = 'Пароль пользователя внешнего сервиса интеграции изменен'; sys = 'EventLog.Key.ExternalIntegrationServiceUserPasswordChanged'", "ru"));
	Terms.Insert("ExternalIntegrationServiceUserPasswordIsSet", NStr("ru = 'Пароль пользователя внешнего сервиса интеграции установлен'; sys = 'EventLog.Key.ExternalIntegrationServiceUserPasswordIsSet'", "ru"));
	Terms.Insert("Active", NStr("ru = 'Активность'; sys = 'EventLog.Key.Active'", "ru"));
	Terms.Insert("ShowHelpHyperlink",  NStr("ru = 'Отображать гиперссылку помощи'; sys = 'EventLog.Key.ShowHelpHyperlink'", "ru"));
	Terms.Insert("HelpURL",  NStr("ru = 'Навигационная ссылка помощи'; sys = 'EventLog.Key.HelpURL'", "ru"));
	Terms.Insert("PasswordRecoveryMethod",  NStr("ru = 'Способ восстановления пароля'; sys = 'EventLog.Key.PasswordRecoveryMethod'", "ru"));
	Terms.Insert("PasswordRecoveryURL",  NStr("ru = 'Навигационная ссылка восстановления пароля'; sys = 'EventLog.Key.PasswordRecoveryURL'", "ru"));	
	Terms.Insert("VerificationCodeLength",  NStr("ru = 'Длина кода подтверждения восстановления пароля'; sys = 'EventLog.Key.VerificationCodeLength'", "ru"));
	Terms.Insert("MaxUnsuccessfulVerificationCodeValidationAttemptsCount",  NStr("ru = 'Максимальное количество неуспешных попыток проверки кода подтверждения восстановления пароля'; sys = 'EventLog.Key.MaxUnsuccessfulVerificationCodeValidationAttemptsCount'", "ru"));
	Terms.Insert("VerificationCodeRefreshRequestLockDuration",  NStr("ru = 'Длительность блокировки запроса обновления кода подтверждения восстановления пароля'; sys = 'EventLog.Key.VerificationCodeRefreshRequestLockDuration'", "ru"));
	Terms.Insert("VerificationCodeEffectivePeriod",  NStr("ru = 'Срок действия кода подтверждения восстановления пароля'; sys = 'EventLog.Key.VerificationCodeEffectivePeriod'", "ru"));  
	Terms.Insert("PasswordRecoverySMTPSecureAuthenticationOnly",  NStr("ru = 'Только защищенная аутентификация SMTP восстановления пароля'; sys = 'EventLog.Key.PasswordRecoverySMTPSecureAuthenticationOnly'", "ru"));  
	Terms.Insert("PasswordRecoveryTokenAuthenticationWhenSendingVerificationCode",  NStr("ru = 'Аутентификация по токену при отправке кода подтверждения восстановления пароля'; sys = 'EventLog.Key.PasswordRecoveryTokenAuthenticationWhenSendingVerificationCode'", "ru"));  
	Terms.Insert("PasswordRecoveryAccessTokenChanged",  NStr("ru = 'Токен доступа восстановления пароля изменен'; sys = 'EventLog.Key.PasswordRecoveryAccessTokenChanged'", "ru"));  
	Terms.Insert("SMTPServerAddress",  NStr("ru = 'Адрес сервера SMTP восстановления пароля'; sys = 'EventLog.Key.SMTPServerAddress'", "ru"));
	Terms.Insert("SMTPUser",  NStr("ru = 'Пользователь SMTP восстановления пароля'; sys = 'EventLog.Key.SMTPUser'", "ru"));
	Terms.Insert("SMTPPassword",  NStr("ru = 'Пароль SMTP восстановления пароля'; sys = 'EventLog.Key.SMTPPassword'", "ru")); 
	Terms.Insert("SMTPPasswordChanged",  NStr("ru = 'Пароль SMTP восстановления пароля изменен'; sys = 'EventLog.Key.SMTPPasswordChanged'", "ru"));
	Terms.Insert("SMTPPort",  NStr("ru = 'Порт SMTP восстановления пароля'; sys = 'EventLog.Key.SMTPPort'", "ru"));
	Terms.Insert("PasswordRecoveryFrom",  NStr("ru = 'Отправитель восстановления пароля'; sys = 'EventLog.Key.PasswordRecoveryFrom'", "ru"));
	Terms.Insert("SenderName",  NStr("ru = 'Имя отправителя восстановления пароля'; sys = 'EventLog.Key.SenderName'", "ru"));
	Terms.Insert("Header",  NStr("ru = 'Заголовок восстановления пароля'; sys = 'EventLog.Key.Header'", "ru"));
	Terms.Insert("HTMLMailText",  NStr("ru = 'Текст сообщения HTML восстановления пароля'; sys = 'EventLog.Key.HTMLMailText'", "ru"));
	Terms.Insert("HTMLMessageText",  NStr("ru = 'Текст сообщения HTML восстановления пароля'; sys = 'EventLog.Key.HTMLMessageText'", "ru"));
	Terms.Insert("UseSSL",  NStr("ru = 'Использовать SSL при отправке кода подтверждения восстановления пароля'; sys = 'EventLog.Key.UseSSL'", "ru")); 
	Terms.Insert("EmailAuthenticationMethod",  NStr("ru = 'Способ аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationMethod'", "ru"));
	Terms.Insert("EmailAuthenticationVerificationCodeLength",  NStr("ru = 'Длина кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationVerificationCodeLength'", "ru"));
	Terms.Insert("EmailAuthenticationMaxUnsuccessfulVerificationCodeValidationAttemptsCount",  NStr("ru = 'Максимальное количество неуспешных попыток проверки кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationMaxUnsuccessfulVerificationCodeValidationAttemptsCount'", "ru"));
	Terms.Insert("EmailAuthenticationVerificationCodeRefreshRequestLockDuration",  NStr("ru = 'Длительность блокировки запроса обновления кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationVerificationCodeRefreshRequestLockDuration'", "ru"));
	Terms.Insert("EmailAuthenticationVerificationCodeEffectivePeriod",  NStr("ru = 'Срок действия кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationVerificationCodeEffectivePeriod'", "ru"));  
	Terms.Insert("EmailAuthenticationSMTPSecureAuthenticationOnly",  NStr("ru = 'Только защищенная аутентификация SMTP аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationSMTPSecureAuthenticationOnly'", "ru"));  
	Terms.Insert("EmailAuthenticationTokenAuthenticationWhenSendingVerificationCode",  NStr("ru = 'Аутентификация по токену при отправке кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationTokenAuthenticationWhenSendingVerificationCode'", "ru"));  
	Terms.Insert("EmailAuthenticationAccessTokenChanged",  NStr("ru = 'Токен доступа аутентификации через электронную почту изменен'; sys = 'EventLog.Key.EmailAuthenticationAccessTokenChanged'", "ru"));  
	Terms.Insert("EmailAuthenticationVerificationCodeAlphabet",  NStr("ru = 'Алфавит кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationVerificationCodeAlphabet'", "ru"));
	Terms.Insert("EmailAuthenticationSMTPServerAddress",  NStr("ru = 'Адрес сервера SMTP аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationSMTPServerAddress'", "ru"));
	Terms.Insert("EmailAuthenticationSMTPUser",  NStr("ru = 'Пользователь SMTP аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationSMTPUser'", "ru"));
	Terms.Insert("EmailAuthenticationSMTPPassword",  NStr("ru = 'Пароль SMTP аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationSMTPPassword'", "ru")); 
	Terms.Insert("EmailAuthenticationSMTPPasswordChanged",  NStr("ru = 'Пароль SMTP аутентификации через электронную почту изменен'; sys = 'EventLog.Key.EmailAuthenticationSMTPPasswordChanged'", "ru"));
	Terms.Insert("EmailAuthenticationSMTPPort",  NStr("ru = 'Порт SMTP аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationSMTPPort'", "ru"));   
	Terms.Insert("EmailAuthenticationFrom",  NStr("ru = 'Отправитель аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationFrom'", "ru"));
	Terms.Insert("EmailAuthenticationSenderName",  NStr("ru = 'Имя отправителя аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationSenderName'", "ru"));
	Terms.Insert("EmailAuthenticationHeader",  NStr("ru = 'Заголовок аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationHeader'", "ru"));
	Terms.Insert("EmailAuthenticationHTMLMailText",  NStr("ru = 'Текст сообщения HTML аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationHTMLMailText'", "ru"));
	Terms.Insert("EmailAuthenticationHTMLMessageText",  NStr("ru = 'Текст сообщения HTML аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationHTMLMessageText'", "ru"));
	Terms.Insert("EmailAuthenticationUseSSLWhenSendingVerificationCode",  NStr("ru = 'Использовать SSL при отправке кода подтверждения аутентификации через электронную почту'; sys = 'EventLog.Key.EmailAuthenticationUseSSLWhenSendingVerificationCode'", "ru"));
	Terms.Insert("DebugServerUser",  NStr("ru = 'Пользователь сервера отладки'; sys = 'EventLog.Key.DebugServerUser'", "ru"));
	Terms.Insert("DebugTargetType",  NStr("ru = 'Тип предмета отладки'; sys = 'EventLog.Key.DebugTargetType'", "ru"));
	Terms.Insert("Expression",  NStr("ru = 'Выражение'; sys = 'EventLog.Key.Expression'", "ru"));
	Terms.Insert("UseStandardPasswordCompromiseCheckList",  NStr("ru = 'Использовать стандартный список проверки раскрытия пароля'; sys = 'EventLog.Key.UseStandardPasswordCompromiseCheckList'", "ru"));
	Terms.Insert("UseSpecifiedPasswordCompromiseCheckList",  NStr("ru = 'Использовать заданный список проверки раскрытия пароля'; sys = 'EventLog.Key.UseSpecifiedPasswordCompromiseCheckList'", "ru"));
	Terms.Insert("UsePasswordCompromiseCheckService",  NStr("ru = 'Использовать сервис проверки раскрытия пароля'; sys = 'EventLog.Key.UsePasswordCompromiseCheckService'", "ru"));
	Terms.Insert("PasswordCompromiseCheckServiceURL",  NStr("ru = 'Адрес сервиса проверки раскрытия пароля'; sys = 'EventLog.Key.PasswordCompromiseCheckServiceURL'", "ru"));
	Terms.Insert("PasswordCompromiseCheckServiceRequestTimeout",  NStr("ru = 'Таймаут запроса сервиса проверки раскрытия пароля'; sys = 'EventLog.Key.PasswordCompromiseCheckServiceRequestTimeout'", "ru"));
	Terms.Insert("IgnorePasswordCompromiseCheckServiceErrors",  NStr("ru = 'Игнорировать ошибки сервиса проверки раскрытия пароля'; sys = 'EventLog.Key.IgnorePasswordCompromiseCheckServiceErrors'", "ru"));
	Terms.Insert("ValuesCountAfterUpdate",  NStr("ru = 'Количество значений после изменения'; sys = 'EventLog.Key.ValuesCountAfterUpdate'", "ru"));
	
	Terms.Insert("Rights",  NStr("ru = 'Права'; sys = 'EventLog.Key.Rights'", "ru"));

	// Информационная база. Изменение административных параметров. _$InfoBase$_.AdministrationParametersChange
	Terms.Insert("DatabaseName", NStr("ru = 'Имя базы данных'; sys = 'EventLog.Key.DatabaseName'", "ru"));
	Terms.Insert("DatabaseServer", NStr("ru = 'Сервер баз данных'; sys = 'EventLog.Key.DatabaseServer'", "ru"));
	Terms.Insert("DBMS", NStr("ru = 'СУБД'; sys = 'EventLog.Key.DBMS'", "ru"));    
	Terms.Insert("DatabaseUser", NStr("ru = 'Пользователь базы данных'; sys = 'EventLog.Key.DatabaseUser'", "ru"));
	Terms.Insert("LockBeginTime", NStr("ru = 'Время начала блокировки'; sys = 'EventLog.Key.LockBeginTime'", "ru"));
	Terms.Insert("LockEndTime", NStr("ru = 'Время окончания блокировки'; sys = 'EventLog.Key.LockEndTime'", "ru"));
	Terms.Insert("LockMessage", NStr("ru = 'Сообщение блокировки'; sys = 'EventLog.Key.LockMessage'", "ru"));
	Terms.Insert("LockParameter", NStr("ru = 'Параметр блокировки'; sys = 'EventLog.Key.LockParameter'", "ru"));
	Terms.Insert("SessionsLockEnabled", NStr("ru = 'Включена блокировка начала сеансов'; sys = 'EventLog.Key.SessionsLockEnabled'", "ru"));
	Terms.Insert("SessionStartPermissionCode", NStr("ru = 'Код разрешения начала сеансов'; sys = 'EventLog.Key.SessionStartPermissionCode'", "ru"));
	Terms.Insert("ExternalSessionManagementConnectionString", NStr("ru = 'Строка параметров внешнего управления сеансами'; sys = 'EventLog.Key.ExternalSessionManagementConnectionString'", "ru"));
	Terms.Insert("ExternalSessionManagementRequired", NStr("ru = 'Обязательное использование внешнего управления сеансами'; sys = 'EventLog.Key.ExternalSessionManagementRequired'", "ru"));
	Terms.Insert("AllowLicenseDistribution", NStr("ru = 'Разрешить выдачу лицензий'; sys = 'EventLog.Key.AllowLicenseDistribution'", "ru"));
	Terms.Insert("SafeModeSecurityProfile", NStr("ru = 'Профиль безопасности безопасного режима'; sys = 'EventLog.Key.SafeModeSecurityProfile'", "ru"));
	Terms.Insert("LockScheduledJobs", NStr("ru = 'Блокировка регламентных заданий'; sys = 'EventLog.Key.LockScheduledJobs'", "ru"));
	Terms.Insert("ConnectionsSecurityLevel", NStr("ru = 'Уровень безопасности соединений'; sys = 'EventLog.Key.ConnectionsSecurityLevel'", "ru"));
	Terms.Insert("SecurityProfile", NStr("ru = 'Профиль безопасности'; sys = 'EventLog.Key.SecurityProfile'", "ru"));
	Terms.Insert("Description", NStr("ru = 'Описание'; sys = 'EventLog.Key.Description'", "ru"));
	Terms.Insert("InfoBaseID", NStr("ru = 'Идентификатор информационной базы'; sys = 'EventLog.Key.InfoBaseID'", "ru"));
	Terms.Insert("ReserveWorkingProcesses", NStr("ru = 'Резервирование рабочих процессов'; sys = 'EventLog.Key.ReserveWorkingProcesses'", "ru"));
	Terms.Insert("DisableLocalSpeechToText", NStr("ru = 'Запретить локальное распознаваниеРечи'; sys = 'EventLog.Key.DisableLocalSpeechToText'", "ru"));
	Terms.Insert("ConfigurationUnloadDelayByWorkingProcessWithoutActiveUsers", NStr("ru = 'Задержка выгрузки конфигурации рабочим процессом без активных пользователей'; sys = 'EventLog.Key.ConfigurationUnloadDelayByWorkingProcessWithoutActiveUsers'", "ru"));                        
	Terms.Insert("MinScheduledJobsStartPeriodWithoutActiveUsers", NStr("ru = 'Минимальный период запуска регламентных заданий без активных пользователей'; sys = 'EventLog.Key.MinScheduledJobsStartPeriodWithoutActiveUsers'", "ru"));
	Terms.Insert("MaxScheduledJobsStartShiftWithoutActiveUsers", NStr("ru = 'Максимальный сдвиг запуска регламентных заданий без активных пользователей'; sys = 'EventLog.Key.MaxScheduledJobsStartShiftWithoutActiveUsers'", "ru"));
	
	// Информационная база. Изменение административных параметров. _$InfoBase$_.AdministrationParametersChange	
	Terms.Insert("Use", NStr("ru = 'Установлена'; sys = 'EventLog.Key.Use'", "ru"));
	Terms.Insert("Begin", NStr("ru = 'Начало'; sys = 'EventLog.Key.Begin'", "ru"));
	Terms.Insert("End", NStr("ru = 'Конец'; sys = 'EventLog.Key.End'", "ru"));    
	Terms.Insert("Message", NStr("ru = 'Сообщение'; sys = 'EventLog.Key.Message'", "ru"));
	Terms.Insert("KeyCode", NStr("ru = 'Код разрешения'; sys = 'EventLog.Key.KeyCode'", "ru"));
	Terms.Insert("Parameter", NStr("ru = 'Параметр'; sys = 'EventLog.Key.Parameter'", "ru"));
	
	// Информационная база. Изменение региональных установок	
	Terms.Insert("LocaleCode", NStr("ru = 'Код локализации'; sys = 'EventLog.Key.LocaleCode'", "ru"));
	Terms.Insert("UseCurrentSessionSettings", NStr("ru = 'Использовать настройки текущего сеанса'; sys = 'EventLog.Key.UseCurrentSessionSettings'", "ru"));
	Terms.Insert("NumbersDecimalSeparator", NStr("ru = 'Разделитель дробной части чисел'; sys = 'EventLog.Key.NumbersDecimalSeparator'", "ru"));
	Terms.Insert("NumbersDigitGroupSeparator", NStr("ru = 'Разделитель групп цифр чисел'; sys = 'EventLog.Key.NumbersDigitGroupSeparator'", "ru"));
	Terms.Insert("NumbersDigitGroupFormat", NStr("ru = 'Формат группировки цифр чисел'; sys = 'EventLog.Key.NumbersDigitGroupFormat'", "ru"));
	Terms.Insert("NegativeNumberPresentation", NStr("ru = 'Представление отрицательных Чисел'; sys = 'EventLog.Key.NegativeNumberPresentation'", "ru"));
	Terms.Insert("BooleanFalsePresentation", NStr("ru = 'Представление булево ""Ложь""'; sys = 'EventLog.Key.BooleanFalsePresentation'", "ru"));
	Terms.Insert("BooleanTruePresentation", NStr("ru = 'Представление булево ""Истина""'; sys = 'EventLog.Key.BooleanTruePresentation'", "ru"));
	Terms.Insert("DatePresentationFormat", NStr("ru = 'Формат представления даты'; sys = 'EventLog.Key.DatePresentationFormat'", "ru"));
	Terms.Insert("TimePresentationFormat", NStr("ru = 'Формат представления времени'; sys = 'EventLog.Key.TimePresentationFormat'", "ru"));
	Terms.Insert("FirstDayOfWeek", NStr("ru = 'Первый день недели'; sys = 'EventLog.Key.FirstDayOfWeek'", "ru"));  
	
	// Информационная база. Изменение конфигурации 
	Terms.Insert("Vendor", NStr("ru = 'Вендор'; sys = 'EventLog.Key.Vendor'", "ru"));

	// Информационная база. Изменение расширений базы данных
	Terms.Insert("UUID", NStr("ru = 'Уникальный идентификатор'; sys = 'EventLog.Key.UUID'", "ru"));
	Terms.Insert("HashSum", NStr("ru = 'Хеш сумма'; sys = 'EventLog.Key.HashSum'", "ru"));
	Terms.Insert("Synonym", NStr("ru = 'Синоним'; sys = 'EventLog.Key.Synonym'", "ru"));
	Terms.Insert("SafeMode", NStr("ru = 'Безопасный режим'; sys = 'EventLog.Key.SafeMode'", "ru"));
	Terms.Insert("Active", NStr("ru = 'Активно'; sys = 'EventLog.Key.Active'", "ru"));
	Terms.Insert("Purpose", NStr("ru = 'Назначение'; sys = 'EventLog.Key.Purpose'", "ru"));
	Terms.Insert("UsedInDistributedInfoBase", NStr("ru = 'Используется в распределенной информационной базе'; sys = 'EventLog.Key.UsedInDistributedInfoBase'", "ru"));
	Terms.Insert("Scope", NStr("ru = 'Область действия'; sys = 'EventLog.Key.Scope'", "ru"));
	Terms.Insert("DefaultRoles", NStr("ru = 'Основные роли'; sys = 'EventLog.Key.DefaultRoles'", "ru"));
	Terms.Insert("UseDefaultRolesForAllUsers", NStr("ru = 'Использовать основные роли для всех пользователей'; sys = 'EventLog.Key.UseDefaultRolesForAllUsers'", "ru"));  
	
	// Сеанс. Внешняя обработки и внешние отчеты
	Terms.Insert("Path", NStr("ru = 'Путь'; sys = 'EventLog.Key.Path'", "ru"));
	Terms.Insert("LanguageCode", NStr("ru = 'Код языка'; sys = 'EventLog.Key.LanguageCode'", "ru"));
	
	// Сеанс. Внешние компоненты
	Terms.Insert("Name", NStr("ru = 'Имя'; sys = 'EventLog.Key.Name'", "ru"));
	Terms.Insert("Location", NStr("ru = 'Местоположение'; sys = 'EventLog.Key.Location'", "ru"));
	Terms.Insert("Type", NStr("ru = 'Тип'; sys = 'EventLog.Key.Type'", "ru"));
	Terms.Insert("AttachmentType", NStr("ru = 'Тип подключения'; sys = 'EventLog.Key.AttachmentType'", "ru"));
	
	// Инфобаза. Изменение области
	Terms.Insert("Parameters", NStr("ru = 'Параметры'; sys = 'EventLog.Key.Parameters'", "ru"));
	Terms.Insert("ExclusiveMode", NStr("ru = 'Монопольный режим'; sys = 'EventLog.Key.ExclusiveMode'", "ru"));
	Terms.Insert("AllowTerminationAtSessionStart", NStr("ru = 'Разрешить завершать при начале сеанса'; sys = 'EventLog.Key.AllowTerminationAtSessionStart'", "ru"));  
	
	// Инфобаза. Профили безопасности
	Terms.Insert("ClusterAdministrator", NStr("ru = 'Администратор кластера'; sys = 'EventLog.Key.ClusterAdministrator'", "ru"));
	Terms.Insert("FileSystemFullAccess", NStr("ru = 'Полный доступ к файловой системе'; sys = 'EventLog.Key.FileSystemFullAccess'", "ru"));
	Terms.Insert("COMObjectFullAccess", NStr("ru = 'Полный доступ к COM объектам'; sys = 'EventLog.Key.COMObjectFullAccess'", "ru"));
	Terms.Insert("AddInFullAccess", NStr("ru = 'Полный доступ к внешним компонентам'; sys = 'EventLog.Key.AddInFullAccess'", "ru"));
	Terms.Insert("ExternalModuleFullAccess", NStr("ru = 'Полный доступ к внешним модулям'; sys = 'EventLog.Key.ExternalModuleFullAccess'", "ru"));
	Terms.Insert("ExternalApplicationsFullAccess", NStr("ru = 'Полный доступ К внешним приложениям'; sys = 'EventLog.Key.ExternalApplicationsFullAccess'", "ru"));
	Terms.Insert("InternetResourcesFullAccess", NStr("ru = 'Полный доступ к интернет ресурсам'; sys = 'EventLog.Key.InternetResourcesFullAccess'", "ru"));
	Terms.Insert("CryptoAvailable", NStr("ru = 'Доступ к криптографии'; sys = 'EventLog.Key.CryptoAvailable'", "ru"));
	Terms.Insert("ModulesAvailableForExtension", NStr("ru = 'Доступные для расширения модули'; sys = 'EventLog.Key.ModulesAvailableForExtension'", "ru"));
	Terms.Insert("ModulesNotAvailableForExtension", NStr("ru = 'Недоступные для расширения модули'; sys = 'EventLog.Key.ModulesNotAvailableForExtension'", "ru")); 
	Terms.Insert("PrivilegedModeAllowed", NStr("ru = 'Разрешить установку привилегированного режима'; sys = 'EventLog.Key.PrivilegedModeAllowed'", "ru"));
	Terms.Insert("AllowAccessRightsExtension", NStr("ru = 'Разрешить расширение прав доступа'; sys = 'EventLog.Key.AllowAccessRightsExtension'", "ru"));
	Terms.Insert("AccessRightsExtensionLimitingRoles", NStr("ru = 'Роли ограничивающие расширение прав доступа'; sys = 'EventLog.Key.AccessRightsExtensionLimitingRoles'", "ru"));
	Terms.Insert("SafeModeProfile", NStr("ru = 'Профиль безопасного режима'; sys = 'EventLog.Key.SafeModeProfile'", "ru"));
	Terms.Insert("AllowExternalCodeExecutionInUnsafeMode", NStr("ru = 'Разрешить выполнение внешнего кода в небезопасном режиме'; sys = 'EventLog.Key.AllowExternalCodeExecutionInUnsafeMode'", "ru"));
	Terms.Insert("PrivilegedModeRoles", NStr("ru = 'Роли привилегированного режима'; sys = 'EventLog.Key.PrivilegedModeRoles'", "ru"));
	Terms.Insert("AllowedAddIns", NStr("ru = 'Разрешенные внешние компоненты'; sys = 'EventLog.Key.AllowedAddIns'", "ru"));
	Terms.Insert("AllowedExternalApplications", NStr("ru = 'Разрешенные внешние приложения'; sys = 'EventLog.Key.AllowedExternalApplications'", "ru"));
	Terms.Insert("AllowedCOMClass", NStr("ru = 'Разрешенные COM классы'; sys = 'EventLog.Key.AllowedCOMClass'", "ru"));
	Terms.Insert("AllowedInternetResources", NStr("ru = 'Разрешенные интернет ресурсы'; sys = 'EventLog.Key.AllowedInternetResources'", "ru"));
	Terms.Insert("AllowedExternalModules", NStr("ru = 'Разрешенные внешние модули'; sys = 'EventLog.Key.AllowedExternalModules'", "ru"));
	Terms.Insert("AllowedVirtualDirectories", NStr("ru = 'Разрешенные виртуальные каталоги'; sys = 'EventLog.Key.AllowedVirtualDirectories'", "ru"));
	Terms.Insert("CommandString", NStr("ru = 'Строка команды'; sys = 'EventLog.Key.CommandString'", "ru"));
	Terms.Insert("ComputerName", NStr("ru = 'Имя компьютера'; sys = 'EventLog.Key.ComputerName'", "ru"));
	Terms.Insert("FileName", NStr("ru = 'Имя файла'; sys = 'EventLog.Key.FileName'", "ru"));
	Terms.Insert("ObjectUUID", NStr("ru = 'Уникальный идентификатор объекта'; sys = 'EventLog.Key.ObjectUUID'", "ru"));
	Terms.Insert("Address", NStr("ru = 'Адрес'; sys = 'EventLog.Key.Address'", "ru"));
	Terms.Insert("Protocol", NStr("ru = 'Протокол'; sys = 'EventLog.Key.Protocol'", "ru"));
	Terms.Insert("Alias", NStr("ru = 'Псевдоним'; sys = 'EventLog.Key.Alias'", "ru"));
	Terms.Insert("ReadingAllowed", NStr("ru = 'Чтение разрешено'; sys = 'EventLog.Key.ReadingAllowed'", "ru"));
	Terms.Insert("WritingAllowed", NStr("ru = 'Запись разрешена'; sys = 'EventLog.Key.WritingAllowed'", "ru"));
		
	Return Terms;
		
EndFunction

Function SpecialEventsNameInArray()
	
	SpecialEvents = New Array;
	SpecialEvents.Add("_$Session$_.Authentication"); 								// 0 - успешная аутентификация
	SpecialEvents.Add("_$Session$_.AuthenticationError");							// 1 - ошибка аутентификации
	SpecialEvents.Add("_$Access$_.Access");											// 2 - доступ к данным
	SpecialEvents.Add("_$Access$_.AccessDenied");									// 3 - ошибка доступа к данным
	SpecialEvents.Add("_$User$_.New");												// 4 - Пользователи.Добавление
	SpecialEvents.Add("_$User$_.Update");											// 5 - Пользователи.Изменение
	SpecialEvents.Add("_$User$_.Delete");											// 6 - Пользователи.Удаление
	SpecialEvents.Add("_$Session$_.ConfigExtensionApplyError");						// 7 - ошибка применения расширения
	SpecialEvents.Add("_$InfoBase$_.ConfigExtensionUpdate");						// 8 - изменение расширения конфигурации
	SpecialEvents.Add("_$InfoBase$_.DBConfigExtensionUpdate");						// 9 - изменение расширения конфигурации БД
	SpecialEvents.Add("_$Data$_.SetPredefinedDataInitialization");					// 10 - установка инициализации предопределенных данных
	SpecialEvents.Add("_$Data$_.PredefinedDataInitialization");						// 11 - инициализация предопределенных данных
	SpecialEvents.Add("_$Data$_.NewPredefinedData");								// 12 - добавление предопределенных данных
	SpecialEvents.Add("_$Data$_.UpdatePredefinedData");								// 13 - изменение предопределенных данных
	SpecialEvents.Add("_$Data$_.DeletePredefinedData");								// 14 - удаление преодопределенных данных
	SpecialEvents.Add("_$InfoBase$_.PredefinedDataUpdate");							// 15 - обновление предопределенных данных
	SpecialEvents.Add("_$User$_.NewError");											// 16 - Пользователи. Ошибка добавления
	SpecialEvents.Add("_$User$_.UpdateError");										// 17 - Пользователи. Ошибка изменения
	SpecialEvents.Add("_$User$_.DeleteError");										// 18 - Пользователи. Ошибка удаления
	SpecialEvents.Add("_$InfoBase$_.EventLogReduce");								// 19 - Информационная база. Сокращение журнала регистрации
	SpecialEvents.Add("_$InfoBase$_.EventLogReduceError");							// 20 - Информационная база. Ошибка сокращения журнала регистрации
	SpecialEvents.Add("_$InfoBase$_.EventLogSettingsUpdate");						// 21 - Информационная база. Изменение параметров журнала регистрации
	SpecialEvents.Add("_$InfoBase$_.EventLogSettingsUpdateError");					// 22 - Информационная база. Ошибка изменения параметров журнала регистрации
	SpecialEvents.Add("_$InfoBase$_.InfoBaseAdmParamsUpdate");						// 23 - Информационная база. Изменение параметров информационной базы (устаревшее)
	SpecialEvents.Add("_$InfoBase$_.InfoBaseAdmParamsUpdateError");					// 24 - Информационная база. Ошибка изменения параметров информационной базы (устаревшее)
	SpecialEvents.Add("_$InfoBase$_.DBConfigExtensionUpdateError");					// 25 - Информационная база. Ошибка изменения расширения конфигурации базы данных
	SpecialEvents.Add("_$Session$_.AuthenticationFirstFactor");						// 26 - пройден первый фактор аутентификации
	SpecialEvents.Add("_$InfoBase$_.SecondFactorAuthTemplateNew");					// 27 - добавление шаблона второго фактора аутентификации (устаревшее)
	SpecialEvents.Add("_$InfoBase$_.SecondFactorAuthTemplateUpdate");				// 28 - обновление шаблона второго фактора аутентификации (устаревшее)
	SpecialEvents.Add("_$InfoBase$_.SecondFactorAuthTemplateDelete");				// 29 - удаление шаблона второго фактора аутентификации (устаревшее)
	SpecialEvents.Add("_$InfoBase$_.IntegrationServiceSettingsUpdate");				// 30 - изменение настроек сервиса интеграции
	SpecialEvents.Add("_$InfoBase$_.IntegrationServiceActiveUpdate");				// 31 - изменение активности сервиса интеграции
	SpecialEvents.Add("_$InfoBase$_.ParametersUpdate");								// 32 - Информационная база. Изменение параметров информационной базы
	SpecialEvents.Add("_$InfoBase$_.ParametersUpdateError");						// 33 - Информационная база. Ошибка изменения параметров информационной базы
	SpecialEvents.Add("_$InfoBase$_.SecondFactorAuthTemplateNew");					// 34 - добавление шаблона второго фактора аутентификации
	SpecialEvents.Add("_$InfoBase$_.SecondFactorAuthTemplateUpdate");				// 35 - обновление шаблона второго фактора аутентификации
	SpecialEvents.Add("_$InfoBase$_.SecondFactorAuthTemplateDelete");				// 36 - удаление шаблона второго фактора аутентификации
	SpecialEvents.Add("_$Session$_.PasswordRecoveryAttempt");						// 37 - Попытка восстановления пароля
	SpecialEvents.Add("_$Session$_.PasswordRecoveryAttemptError");					// 38 - Попытка восстановления пароля
	SpecialEvents.Add("_$InfoBase$_.AdditionalAuthenticationSettingsUpdate");		// 39 - Изменение дополнительных настроек аутентификации
	SpecialEvents.Add("_$InfoBase$_.AdditionalAuthenticationSettingsUpdateError");	// 40 - Изменение дополнительных настроек аутентификации
	SpecialEvents.Add("_$Debug$_.DebugTargetAttach");								// 41 - Подключение предмета отладки
	SpecialEvents.Add("_$Debug$_.DebugTargetDetach");								// 42 - Отключение предмета отладки
	SpecialEvents.Add("_$Debug$_.ExpressionEval");									// 43 - Вычисление выражения (для совместимости)
	SpecialEvents.Add("_$InfoBase$_.UserPasswordPolicyNew");						// 44 - добавление политики паролей пользователей
	SpecialEvents.Add("_$InfoBase$_.UserPasswordPolicyNewError");					// 45 - ошибка добавления политики паролей пользователей
	SpecialEvents.Add("_$InfoBase$_.UserPasswordPolicyUpdate");						// 46 - обновление политики паролей пользователей
	SpecialEvents.Add("_$InfoBase$_.UserPasswordPolicyUpdateError");				// 47 - ошибка обновления политики паролей пользователей
	SpecialEvents.Add("_$InfoBase$_.UserPasswordPolicyDelete");						// 48 - удаление политики паролей пользователей
	SpecialEvents.Add("_$InfoBase$_.UserPasswordPolicyDeleteError");				// 49 - ошибка удаления политики паролей пользователей
	SpecialEvents.Add("_$Session$_.PasswordChangeError");							// 50 - Ошибка смены пароля пользователя
	SpecialEvents.Add("_$Debug$_.ExpressionEvaluation");							// 51 - Вычисление выражения
	SpecialEvents.Add("_$Data$_.DataHistorySettingsUpdate");                        // 52 - Изменение настроек истории данных {#60001709#}
	SpecialEvents.Add("_$Session$_.PasswordRequirementsViolationOnAuthentication"); // 53 - Несоответствие пароля требованиям при аутентификации
	SpecialEvents.Add("_$Session$_.PasswordCompromiseCheckServiceErrorOnAuthentication");// 54 - Ошибка сервиса проверки раскрытия паролей при аутентификации
	SpecialEvents.Add("_$InfoBase$_.PasswordCompromiseCheckServiceError");          // 55 - Ошибка сервиса проверки раскрытия паролей
	SpecialEvents.Add("_$InfoBase$_.PasswordCompromiseCheckListUpdate");            // 56 - Изменение списка проверки раскрытия пароля
	SpecialEvents.Add("_$InfoBase$_.PasswordCompromiseCheckListUpdateError");       // 57 - Ошибка изменения списка проверки раскрытия пароля 
	SpecialEvents.Add("_$InfoBase$_.AdministrationParametersChange");       // 58 - Информационная база. Изменение административных параметров
    SpecialEvents.Add("_$InfoBase$_.RoleUpdate"); // 59 - Информационная база. Изменение роли
	SpecialEvents.Add("_$User$_.PermissionChange"); // 60 - Пользователи. Изменение прав доступа
	SpecialEvents.Add("_$InfoBase$_.SessionLockChange"); // 61 - Информационная база. Изменение блокировки начала сеансов
	SpecialEvents.Add("_$InfoBase$_.SessionLockChangeError"); // 62 - Информационная база. Ошибка изменения блокировки начала сеансов
	SpecialEvents.Add("_$InfoBase$_.RegionalSettingsChange"); // 63 - Информационная база. Изменение блокировки начала сеансов
	SpecialEvents.Add("_$InfoBase$_.RegionalSettingsChangeError"); // 64 - Информационная база. Ошибка изменения блокировки начала сеансов 
	
	SpecialEvents.Add("_$InfoBase$_.ConfigUpdate"); // 65 - Информационная база. Изменение конфигурации
	SpecialEvents.Add("_$InfoBase$_.ConfigUpdateError"); // 66 - Информационная база. Ошибка изменения конфигурации
    SpecialEvents.Add("_$InfoBase$_.DBConfigUpdate"); // 67 - Информационная база. Изменение конфигурации базы данных
	SpecialEvents.Add("_$InfoBase$_.DBConfigUpdateError"); // 68 - Информационная база. Ошибка обновления конфигурации базы данных
	SpecialEvents.Add("_$InfoBase$_.DBConfigBackgroundUpdateError"); // 69 - Информационная база. Ошибка фонового изменения конфигурации базы данных 
	
	SpecialEvents.Add("_$InfoBase$_.ConfigExtensionUpdateError"); // 70 - Информационная база. Ошибка изменения расширения конфигурации
	SpecialEvents.Add("_$InfoBase$_.DBConfigExtensionInsert"); // 71 - Информационная база. Добавление расширения конфигурации базы данных
    SpecialEvents.Add("_$InfoBase$_.DBConfigExtensionInsertError"); // 72 - Информационная база. Ошибка добавления расширения конфигурации базы данных
	SpecialEvents.Add("_$InfoBase$_.DBConfigExtensionDelete"); // 73 - Информационная база. Удаление расширения конфигурации базы данных
	SpecialEvents.Add("_$InfoBase$_.DBConfigExtensionDeleteError"); // 74 - Информационная база. Ошибка удаления расширения конфигурации базы данных       
	
	SpecialEvents.Add("_$Session$_.ExternalDataProcessorConnect"); // 75 - Сеанс. Подключение внешней обработки
	SpecialEvents.Add("_$Session$_.ExternalDataProcessorConnectError"); // 76 - Сеанс. Ошибка подключения внешней обработки
    SpecialEvents.Add("_$Session$_.ExternalReportConnect"); // 77 - Сеанс. Подключение внешнего отчета
	SpecialEvents.Add("_$Session$_.ExternalReportConnectError"); // 78 - Сеанс. Ошибка подключения внешнего отчета
	
	SpecialEvents.Add("_$Session$_.ExternalDataProcessorConnect"); // 79 - Сеанс. Подключение внешней обработки
	SpecialEvents.Add("_$Session$_.ExternalDataProcessorConnectError"); // 80 - Сеанс. Ошибка подключения внешней обработки
    SpecialEvents.Add("_$Session$_.ExternalReportConnect"); // 81 - Сеанс. Подключение внешнего отчета
	SpecialEvents.Add("_$Session$_.ExternalReportConnectError"); // 82 - Сеанс. Ошибка подключения внешнего отчета    
	
	SpecialEvents.Add("_$Session$_.AddInAttach"); // 83 - Сеанс.Подключение внешней компоненты
	SpecialEvents.Add("_$Session$_.AddInAttachError"); // 84 - Сеанс. Ошибка подключения внешней компоненты
    SpecialEvents.Add("_$InfoBase$_.ExclusiveModeChange"); // 85 - Сеанс. Подключение внешнего отчета
	SpecialEvents.Add("_$InfoBase$_.ExclusiveModeChangeError"); // 86 - Сеанс. Ошибка подключения внешнего отчета
	
	SpecialEvents.Add("_$InfoBase$_.SecurityProfileChange"); // 87 - Информационная база. Изменение профиля безопасности
	
	Return SpecialEvents;

EndFunction

Function DictionaryTermRu2En() 
	
	Terms = New Structure;   
	
	Terms.Insert("ДатаНачала", "StartDate");
	Terms.Insert("ДатаОкончания", "EndDate");
	Terms.Insert("Пользователь", "User");
	Terms.Insert("Компьютер", "Computer");
	Terms.Insert("ИмяПриложения", "ApplicationName");
	Terms.Insert("Событие", "Event");
	Terms.Insert("Метаданные", "Metadata");
	Terms.Insert("РабочийСервер", "ServerName");
	Terms.Insert("ОсновнойIPПорт", "Port");
	Terms.Insert("ВспомогательныйIPПорт", "SyncPort");
	Terms.Insert("Уровень", "Level");
	Terms.Insert("Дата", "Date");
	Terms.Insert("Комментарий", "Comment");
	Terms.Insert("Данные", "Data");
	Terms.Insert("ПредставлениеДанных", "DataPresentation");
	Terms.Insert("ИмяПользователя", "UserName");
	Terms.Insert("ПредставлениеПриложения", "ApplicationPresentation");
	Terms.Insert("ПредставлениеСобытия", "EventPresentation");
	Terms.Insert("ПредставлениеМетаданных", "MetadataPresentation");
	Terms.Insert("СтатусТранзакции", "TransactionStatus");
	Terms.Insert("Транзакция", "TransactionID");
	Terms.Insert("Сеанс", "Session");
	Terms.Insert("Соединение", "Connection");
	Terms.Insert("РазделениеДанныхСеанса", "SessionDataSeparation");
	Terms.Insert("ПредставлениеРазделенияДанныхСеанса", "SessionDataSeparationPresentation");
	Terms.Insert("РазделениеДанныхСеансаЗначения", "SessionDataSeparationValues");
	
	Terms.Insert("ОбъектДоступа", "AccessObject");
	Terms.Insert("Право", "Right");
	Terms.Insert("Объект", "Object");
	Terms.Insert("Действие", "Action");
	Terms.Insert("Объекты", "Objects");
	
	Terms.Insert("ПользовательОС", "OSUser");
	Terms.Insert("ТекущийПользовательОС", "CurrentOSUser");
	Terms.Insert("ЭмитентТокенаДоступа", "AccessTokenIssuer");
	Terms.Insert("ИдентификаторТокенаДоступа", "AccessTokenID");
	
	Terms.Insert("Имя", "Name");
	Terms.Insert("АутентификацияОС", "OSAuthentication");
	Terms.Insert("АутентификацияСтандартная", "StandardAuthentication");
	Terms.Insert("АутентификацияЧерезЭлектроннуюПочту", "EmailAuthentication");
	Terms.Insert("ЗапрещеноИзменятьПароль", "CannotChangePassword");
	Terms.Insert("ЗапрещеноВосстанавливатьПароль", "CannotRecoveryPassword");
	Terms.Insert("АдресЭлектроннойПочты", "Email");    
	Terms.Insert("КлючиСопоставленияПользователя", "UserMatchingKeys");
	Terms.Insert("ИмяПолитикиПаролей", "PasswordPolicyName");
	Terms.Insert("ДатаУстановкиПароля", "PasswordSettingDate");
	Terms.Insert("ПарольНеСоответствуетТребованиям", "PasswordDoesNotSatisfyRequirements");
	Terms.Insert("ОсновнойИнтерфейс", "DefaultInterface");
	Terms.Insert("ПарольИзменен", "PasswordChanged");
	Terms.Insert("ПарольУстановлен", "PasswordIsSet");
	Terms.Insert("ПоказыватьВСпискеВыбора", "ShowInList");
	Terms.Insert("ПолноеИмя", "FullName");
	Terms.Insert("РежимЗапуска", "RunMode");
	Terms.Insert("Роли", "Roles");
	Terms.Insert("Язык", "Language");
	Terms.Insert("Ссылка", "Reference");
	Terms.Insert("ИмяПредопределенныхДанных", "PredefinedDataName");
	Terms.Insert("СтароеИмяПредопределенныхДанных", "OldPredefinedDataName");
	Terms.Insert("НовоеИмяПредопределенныхДанных", "NewPredefinedDataName");
	Terms.Insert("РазделениеДанных", "DataSeparation");
	Terms.Insert("ВидИзменения", "ChangeType");
	Terms.Insert("АутентификацияOpenID", "OpenIDAuthentication");
	Terms.Insert("АутентификацияOpenIDConnect", "OpenIDConnectAuthentication");
	Terms.Insert("АутентификацияТокеномДоступа", "AccessTokenAuthentication");
	Terms.Insert("АутентификацияQRКодом", "QRCodeAuthentication");
	Terms.Insert("ЗащитаОтОпасныхДействий", "UnsafeOperationProtection");
	Terms.Insert("Уровни", "Levels");
	Terms.Insert("ПериодРазделения", "SplitPeriod");
	Terms.Insert("ФорматЖурналаРегистрации", "EventLogFormat");
	Terms.Insert("ИмяСобытия", "EventName");
	Terms.Insert("СобытиеРегистрируется", "EventIsLogged");
	Terms.Insert("Дата", "Date");
	Terms.Insert("ВремяОжиданияБлокировки", "LockWaitTime");
	Terms.Insert("МинимальнаяДлинаПаролейПользователей", "UserPasswordMinLength");
	Terms.Insert("ПроверкаСложностиПаролейПользователей", "UserPasswordStrengthCheck");  
	Terms.Insert("МинимальныйСрокДействияПаролейПользователей", "UserPasswordMinAge");
    Terms.Insert("МаксимальныйСрокДействияПаролейПользователей", "UserPasswordMaxAge");
    Terms.Insert("ОграничениеПовторенияПаролейПользователейСредиПоследних", "UserPasswordReuseLimit");
	Terms.Insert("ТипАлгоритмаХешированияПаролейПользователей", "UserPasswordHashAlgorithmType");
	Terms.Insert("СрокПредупрежденияОбИстеченииСрокаДействияПаролейПользователей", "UserPasswordExpirationNotificationPeriod");
	Terms.Insert("ПроверкаРаскрытияПаролейПользователей", "UserPasswordCompromiseCheck");  
	Terms.Insert("ДействиеПриНесоответствииПаролейПользователейТребованиямПриАутентификации", "ActionOnUserPasswordRequirementsViolationOnAuthentication");
	Terms.Insert("МинимальнаяДлинаПаролей", "PasswordMinLength");
	Terms.Insert("ПроверкаСложностиПаролей", "PasswordStrengthCheck");  
	Terms.Insert("МинимальныйСрокДействияПаролей", "PasswordMinAge");
    Terms.Insert("МаксимальныйСрокДействияПаролей", "PasswordMaxAge");
    Terms.Insert("ОграничениеПовторенияПаролейСредиПоследних", "PasswordReuseLimit");
	Terms.Insert("СрокПредупрежденияОбИстеченииСрокаДействияПаролей", "PasswordExpirationNotificationPeriod");	
	Terms.Insert("ПроверкаРаскрытияПаролей", "PasswordCompromiseCheck");    
	Terms.Insert("ДействиеПриНесоответствииПаролейТребованиямПриАутентификации", "ActionOnPasswordRequirementsViolationOnAuthentication");
	Terms.Insert("ВремяЗасыпанияПассивногоСеанса", "PassiveSessionHibernateTime");
	Terms.Insert("ВремяЗавершенияСпящегоСеанса", "HibernateSessionTerminateTime");
	Terms.Insert("ВремяПредупрежденияОЗавершенииСеансаПриБездействии", "InactivityTimeForTerminateSessionNotification"); 
	Terms.Insert("ВремяЗавершенияСеансаПриБездействии", "InactivityTimeForTerminateSession");   
	Terms.Insert("ИмяШаблонаНастройкиВторогоФактораАутентификации", "SecondAuthenticationFactorSettingsTemplateName");
	Terms.Insert("НастройкиВторогоФактораАутентификации", "SecondAuthenticationFactorSettings");
	Terms.Insert("ОбработкаНастроекВторогоФактораАутентификации", "SecondAuthenticationFactorSettingsProcessing");
	Terms.Insert("ТипАлгоритмаХешированияПароля", "PasswordHashAlgorithmType");
	Terms.Insert("ИспользоватьСледующуюПриОшибке", "UseNextIfFailed");
	Terms.Insert("НеИспользовать", "DontUse");
	Terms.Insert("АдресВнешнегоСервисаИнтеграции", "ExternalIntegrationServiceAddress");
	Terms.Insert("ИмяПользователяВнешнегоСервисаИнтеграции", "ExternalIntegrationServiceUserName");
	Terms.Insert("ИмяПользователя", "UserName");
	Terms.Insert("ПарольПользователяВнешнегоСервисаИнтеграцииИзменен", "ExternalIntegrationServiceUserPasswordChanged");
	Terms.Insert("ПарольПользователяВнешнегоСервисаИнтеграцииУстановлен", "ExternalIntegrationServiceUserPasswordIsSet");
	Terms.Insert("Активность", "Active");	
	Terms.Insert("ОтображатьГиперссылкуПомощи", "ShowHelpHyperlink");
	Terms.Insert("НавигационнаяСсылкаПомощи", "HelpURL");
	Terms.Insert("СпособВосстановленияПароля", "PasswordRecoveryMethod");
	Terms.Insert("НавигационнаяСсылкаВосстановленияПароля", "PasswordRecoveryURL");
	Terms.Insert("ДлинаКодаПодтверждения", "VerificationCodeLength");
	Terms.Insert("МаксимальноеКоличествоНеуспешныхПопытокПроверкиКодаПодтверждения", "MaxUnsuccessfulVerificationCodeValidationAttemptsCount");
	Terms.Insert("ДлительностьБлокировкиЗапросаОбновленияКодаПодтверждения", "VerificationCodeRefreshRequestLockDuration");     
	Terms.Insert("СрокДействияКодаПодтверждения", "VerificationCodeEffectivePeriod");    
	Terms.Insert("ТолькоЗащищеннаяАутентификацияSMTPВосстановленияПароля", "PasswordRecoverySMTPSecureAuthenticationOnly");
	Terms.Insert("АутентификацияПоТокенуПриОтправкеКодаПодтвержденияВосстановленияПароля", "PasswordRecoveryTokenAuthenticationWhenSendingVerificationCode");   
	Terms.Insert("ТокенДоступаВосстановленияПароляИзменен", "PasswordRecoveryAccessTokenChanged");
	Terms.Insert("АдресСервераSMTP", "SMTPServerAddress");
	Terms.Insert("ПользовательSMTP", "SMTPUser");
	Terms.Insert("ПарольSMTP", "SMTPPassword");    
	Terms.Insert("ПарольSMTPИзменен", "SMTPPasswordChanged");
	Terms.Insert("ПортSMTP", "SMTPPort");   
	Terms.Insert("ОтправительВосстановленияПароля", "PasswordRecoveryFrom");
	Terms.Insert("ИмяОтправителя", "SenderName");
	Terms.Insert("Заголовок", "Header");
	Terms.Insert("ТекстCообщенияHTML", "HTMLMessageText");
	Terms.Insert("ИспользоватьSSL", "UseSSL");
	Terms.Insert("СпособАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationMethod"); 
	Terms.Insert("ДлинаКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationVerificationCodeLength");
	Terms.Insert("МаксимальноеКоличествоНеуспешныхПопытокПроверкиКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationMaxUnsuccessfulVerificationCodeValidationAttemptsCount");
	Terms.Insert("ДлительностьБлокировкиЗапросаОбновленияКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationVerificationCodeRefreshRequestLockDuration");
	Terms.Insert("СрокДействияКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationVerificationCodeEffectivePeriod");
	Terms.Insert("ТолькоЗащищеннаяАутентификацияSMTPАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationSMTPSecureAuthenticationOnly");
	Terms.Insert("АутентификацияПоТокенуПриОтправкеКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationTokenAuthenticationWhenSendingVerificationCode");   
	Terms.Insert("ТокенДоступаАутентификацииЧерезЭлектроннуюПочтуИзменен", "EmailAuthenticationAccessTokenChanged");
    Terms.Insert("АлфавитКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationVerificationCodeAlphabet");
	Terms.Insert("АдресСервераSMTPАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationSMTPServerAddress");
	Terms.Insert("ПользовательSMTPАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationSMTPUser");
	Terms.Insert("ПарольSMTPАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationSMTPPassword");  
	Terms.Insert("ПарольSMTPАутентификацииЧерезЭлектроннуюПочтуИзменен", "EmailAuthenticationSMTPPasswordChanged");
	Terms.Insert("ПортSMTPАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationSMTPPort");   
	Terms.Insert("ОтправительАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationFrom");
	Terms.Insert("ИмяОтправителяАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationSenderName");
	Terms.Insert("ЗаголовокАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationHeader");
	Terms.Insert("ТекстCообщенияHTMLАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationHTMLMessageText");
	Terms.Insert("ИспользоватьSSLПриОтправкеКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту", "EmailAuthenticationUseSSLWhenSendingVerificationCode");
	Terms.Insert("РазрешитьАвтоматическоеСохранениеАутентификации", "AllowAutoSaveAuthentication");
	Terms.Insert("АвтоматическиСохранятьАутентификациюПоУмолчанию", "AutoSaveAuthenticationByDefault");
	Terms.Insert("ВремяЖизниАвтоматическиСохраненнойАутентификации", "AutoSavedAuthenticationLifeTime");
	Terms.Insert("ИспользоватьСтандартныйСписокПроверкиРаскрытияПароля", "UseStandardPasswordCompromiseCheckList");
	Terms.Insert("ИспользоватьЗаданныйСписокПроверкиРаскрытияПароля", "UseSpecifiedPasswordCompromiseCheckList");
	Terms.Insert("ИспользоватьСервисПроверкиРаскрытияПароля", "UsePasswordCompromiseCheckService");
	Terms.Insert("АдресСервисаПроверкиРаскрытияПароля", "PasswordCompromiseCheckServiceURL");
	Terms.Insert("ТаймаутЗапросаСервисаПроверкиРаскрытияПароля", "PasswordCompromiseCheckServiceRequestTimeout");  
	Terms.Insert("ИгнорироватьОшибкиСервисаПроверкиРаскрытияПароля", "IgnorePasswordCompromiseCheckServiceErrors");
	Terms.Insert("ПользовательСервераОтладки", "DebugServerUser");
	Terms.Insert("ТипПредметаОтладки", "DebugTargetType");
	Terms.Insert("Выражение", "Expression");
	Terms.Insert("КоличествоЗначенийПослеИзменения", "ValuesCountAfterUpdate");     
	
	Terms.Insert("Права", "Rights"); 
	
    // Информационная база. Изменение административных параметров. _$InfoBase$_.AdministrationParametersChange
	Terms.Insert("ИмяБазыДанных", "DatabaseName");
	Terms.Insert("СерверБазДанных", "DatabaseServer");
    Terms.Insert("СУБД", "DBMS");
  	Terms.Insert("ПользовательБазыДанных", "DatabaseUser");
	Terms.Insert("ВремяНачалаБлокировки", "LockBeginTime");
	Terms.Insert("ВремяОкончанияБлокировки", "LockEndTime");
	Terms.Insert("СообщениеБлокировки", "LockMessage");
	Terms.Insert("ПараметрБлокировки", "LockParameter");
	Terms.Insert("ВключенаБлокировкаНачалаСеансов", "SessionsLockEnabled");
	Terms.Insert("ВключенаБлокировкаНачалаСеансов", "SessionsLockEnabled");
	Terms.Insert("КодРазрешенияНачалаСеансов", "SessionStartPermissionCode");
	Terms.Insert("СтрокаПараметровВнешнегоУправленияСеансами", "ExternalSessionManagementConnectionString");
	Terms.Insert("ОбязательноеИспользованиеВнешнегоУправленияСеансами", "ExternalSessionManagementRequired");
	Terms.Insert("РазрешитьВыдачуЛицензий", "AllowLicenseDistribution");
	Terms.Insert("ПрофильБезопасностиБезопасногоРежима", "SafeModeSecurityProfile");
	Terms.Insert("БлокировкаРегламентныхЗаданий", "LockScheduledJobs");
	Terms.Insert("УровеньБезопасностиСоединений", "ConnectionsSecurityLevel");
	Terms.Insert("ПрофильБезопасности", "SecurityProfile");
	Terms.Insert("Описание", "Description");
	Terms.Insert("ИдентификаторИнформационнойБазы", "InfoBaseID");
	Terms.Insert("РезервированиеРабочихПроцессов", "ReserveWorkingProcesses");
	Terms.Insert("ЗапретитьЛокальноеРаспознаваниеРечи", "DisableLocalSpeechToText");
	Terms.Insert("ЗадержкаВыгрузкиКонфигурацииРабочимПроцессомБезАктивныхПользователей", "ConfigurationUnloadDelayByWorkingProcessWithoutActiveUsers");
	Terms.Insert("ЗадержкаВыгрузкиКонфигурацииРабочимПроцессомБезАктивныхПользователей", "ConfigurationUnloadDelayByWorkingProcessWithoutActiveUsers");
	Terms.Insert("МинимальныйПериодЗапускаРегламентныхЗаданийБезАктивныхПользователей", "MinScheduledJobsStartPeriodWithoutActiveUsers");
    Terms.Insert("МаксимальныйСдвигЗапускаРегламентныхЗаданийБезАктивныхПользователей", "MaxScheduledJobsStartShiftWithoutActiveUsers"); 
	
	// Информационная база. Изменение блокировки начала сеансов       
	Terms.Insert("Установлена", "Use");
	Terms.Insert("Начало", "Begin");
	Terms.Insert("Конец", "End");
	Terms.Insert("Сообщение", "Message");
	Terms.Insert("КодРазрешения", "KeyCode");
	Terms.Insert("Параметр", "Parameter"); 
	
	// Информационная база. Изменение региональных установок       
	Terms.Insert("КодЛокализации", "LocaleCode");
	Terms.Insert("ИспользоватьНастройкиТекущегоСеанса", "UseCurrentSessionSettings");
	Terms.Insert("РазделительДробнойЧастиЧисел", "NumbersDecimalSeparator");
	Terms.Insert("РазделительГруппЦифрЧисел", "NumbersDigitGroupSeparator");
	Terms.Insert("ФорматГруппировкиЦифрЧисел", "NumbersDigitGroupFormat");
	Terms.Insert("ПредставлениеОтрицательныхЧисел", "NegativeNumberPresentation");
	Terms.Insert("ПредставлениеБулевоЛожь", "BooleanFalsePresentation");
	Terms.Insert("ПредставлениеБулевоИстина", "BooleanTruePresentation");
	Terms.Insert("ФорматПредставленияДаты", "DatePresentationFormat");
	Terms.Insert("ФорматПредставленияВремени", "TimePresentationFormat");
	Terms.Insert("ПервыйДеньНедели", "FirstDayOfWeek");	    
	
	// Информационная база. Изменение конфигурации  
	Terms.Insert("Вендор", "Vendor"); 
	
	// Информационная база. Изменение расширений базы данных 
	Terms.Insert("УникальныйИдентификатор", "UUID");
	Terms.Insert("ХешСумма", "HashSum");
	Terms.Insert("Синоним", "Synonym");
	Terms.Insert("БезопасныйРежим", "SafeMode");
	Terms.Insert("Активно", "Active");
	Terms.Insert("Назначение", "Purpose");
	Terms.Insert("ИспользуетсяВРаспределеннойИнформационнойБазе", "UsedInDistributedInfoBase");
	Terms.Insert("ОбластьДействия", "Scope");
	Terms.Insert("ОсновныеРоли", "DefaultRoles");
	Terms.Insert("ИспользоватьОсновныеРолиДляВсехПользователей", "UseDefaultRolesForAllUsers");
	
	// Сеанс. Внешняя обработки и внешние отчеты
	Terms.Insert("Путь", "Path");
	Terms.Insert("КодЯзыка", "LanguageCode");
	
	// Сеанс. Внешние компоненты
	Terms.Insert("Имя", "Name");
	Terms.Insert("Местоположение", "Location");
	Terms.Insert("Тип", "Type");
	Terms.Insert("ТипПодключения", "AttachmentType");
	
	// Инфобаза. Изменение области
	Terms.Insert("Параметры", "Parameters");
	Terms.Insert("МонопольныйРежим", "ExclusiveMode");
	Terms.Insert("РазрешитьЗавершатьПриНачалеСеанса", "AllowTerminationAtSessionStart");
	
	// Инфобаза. Профили безопасности
	Terms.Insert("ClusterAdministrator", "АдминистраторКластера");
	Terms.Insert("FileSystemFullAccess", "ПолныйДоступКФайловойСистеме");
	Terms.Insert("COMObjectFullAccess", "ПолныйДоступКCOMОбъектам");
	Terms.Insert("AddInFullAccess", "ПолныйДоступКВнешнимКомпонентам");
	Terms.Insert("ExternalModuleFullAccess", "ПолныйДоступКВнешнимМодулям");
	Terms.Insert("ExternalApplicationsFullAccess", "ПолныйДоступКВнешнимПриложениям");
	Terms.Insert("InternetResourcesFullAccess", "ПолныйДоступКИнтернетРесурсам");
	Terms.Insert("CryptoAvailable", "ДоступККриптографии");
	Terms.Insert("ModulesAvailableForExtension", "ДоступныеДляРасширенияМодули");
	Terms.Insert("ModulesNotAvailableForExtension", "НедоступныеДляРасширенияМодули");
	Terms.Insert("PrivilegedModeAllowed", "РазрешитьУстановкуПривилегированногоРежима");
	Terms.Insert("AllowAccessRightsExtension", "РазрешитьРасширениеПравДоступа");
	Terms.Insert("AccessRightsExtensionLimitingRoles", "РолиОграничивающиеРасширениеПравДоступа");
	Terms.Insert("SafeModeProfile", "ПрофильБезопасногоРежима");
	Terms.Insert("AllowExternalCodeExecutionInUnsafeMode", "РазрешитьВыполнениеВнешнегоКодаВНебезопасномРежиме");
	Terms.Insert("PrivilegedModeRoles", "РолиПривилегированногоРежима");
	Terms.Insert("AllowedAddIns", "РазрешенныеВнешниеКомпоненты");
	Terms.Insert("AllowedExternalApplications", "РазрешенныеВнешниеПриложения");
	Terms.Insert("AllowedCOMClass", "РазрешенныеCOMКлассы");
	Terms.Insert("AllowedInternetResources", "РазрешенныеИнтернетРесурсы");
	Terms.Insert("AllowedExternalModules", "РазрешенныеВнешниеМодули");
	Terms.Insert("AllowedVirtualDirectories", "РазрешенныеВиртуальныеКаталоги");
	Terms.Insert("CommandString", "СтрокаКоманды");
	Terms.Insert("ComputerName", "ИмяКомпьютера");
	Terms.Insert("FileName", "ИмяФайла");
	Terms.Insert("ObjectUUID", "УникальныйИдентификаторОбъекта");
	Terms.Insert("Address", "Адрес");
	Terms.Insert("Protocol", "Протокол");
	Terms.Insert("Alias", "Псевдоним");
	Terms.Insert("ReadingAllowed", "ЧтениеРазрешено");
	Terms.Insert("WritingAllowed", "ЗаписьРазрешена");

	Return Terms;
	
EndFunction

Function DictionaryTermEn2Ru() 
	
	Terms = New Structure;
	
	Terms.Insert("StartDate", "ДатаНачала");
	Terms.Insert("EndDate", "ДатаОкончания");
	Terms.Insert("User", "Пользователь");
	Terms.Insert("Computer", "Компьютер");
	Terms.Insert("ApplicationName", "ИмяПриложения");
	Terms.Insert("Event", "Событие");
	Terms.Insert("Metadata", "Метаданные");
	Terms.Insert("ServerName", "РабочийСервер");
	Terms.Insert("Port", "ОсновнойIPПорт");
	Terms.Insert("SyncPort", "ВспомогательныйIPПорт");
	Terms.Insert("Level", "Уровень");
	Terms.Insert("Date", "Дата");
	Terms.Insert("Comment", "Комментарий");
	Terms.Insert("Data", "Данные");
	Terms.Insert("DataPresentation", "ПредставлениеДанных");
	Terms.Insert("UserName", "ИмяПользователя");
	Terms.Insert("ApplicationPresentation", "ПредставлениеПриложения");
	Terms.Insert("EventPresentation", "ПредставлениеСобытия");
	Terms.Insert("MetadataPresentation", "ПредставлениеМетаданных");
	Terms.Insert("TransactionStatus", "СтатусТранзакции");
	Terms.Insert("TransactionID", "Транзакция");
	Terms.Insert("Session", "Сеанс");
	Terms.Insert("Connection", "Соединение");
	Terms.Insert("SessionDataSeparation", "РазделениеДанныхСеанса");
	Terms.Insert("SessionDataSeparationPresentation", "ПредставлениеРазделенияДанныхСеанса");
	Terms.Insert("SessionDataSeparationValues", "РазделениеДанныхСеансаЗначения");
	Terms.Insert("AccessObject", "ОбъектДоступа");
	Terms.Insert("Right", "Право");
	Terms.Insert("Object", "Объект");
	Terms.Insert("Action", "Действие");
	Terms.Insert("Objects", "Объекты");
	Terms.Insert("OSUser", "ПользовательОС");
	Terms.Insert("CurrentOSUser", "ТекущийПользовательОС");
	Terms.Insert("AccessTokenIssuer", "ЭмитентТокенаДоступа");
	Terms.Insert("AccessTokenID", "ИдентификаторТокенаДоступа");	
	Terms.Insert("Name", "Имя");
	Terms.Insert("OSAuthentication", "АутентификацияОС");
	Terms.Insert("StandardAuthentication", "АутентификацияСтандартная");
	Terms.Insert("EmailAuthentication", "АутентификацияЧерезЭлектроннуюПочту");
	Terms.Insert("CannotChangePassword", "ЗапрещеноИзменятьПароль");
	Terms.Insert("CannotRecoveryPassword", "ЗапрещеноВосстанавливатьПароль");
	Terms.Insert("Email", "АдресЭлектроннойПочты");  
	Terms.Insert("UserMatchingKeys", "КлючиСопоставленияПользователя");
	Terms.Insert("PasswordPolicyName", "ИмяПолитикиПаролей");
    Terms.Insert("PasswordSettingDate", "ДатаУстановкиПароля");
	Terms.Insert("PasswordDoesNotSatisfyRequirements", "ПарольНеСоответствуетТребованиям");
	Terms.Insert("DefaultInterface", "ОсновнойИнтерфейс");
	Terms.Insert("PasswordChanged", "ПарольИзменен");
	Terms.Insert("PasswordIsSet", "ПарольУстановлен");
	Terms.Insert("ShowInList", "ПоказыватьВСпискеВыбора");
	Terms.Insert("FullName", "ПолноеИмя");
	Terms.Insert("RunMode", "РежимЗапуска");
	Terms.Insert("Roles", "Роли");
	Terms.Insert("Language", "Язык");
	Terms.Insert("Reference", "Ссылка");
	Terms.Insert("PredefinedDataName", "ИмяПредопределенныхДанных");
	Terms.Insert("OldPredefinedDataName", "СтароеИмяПредопределенныхДанных");
	Terms.Insert("NewPredefinedDataName", "НовоеИмяПредопределенныхДанных");
	Terms.Insert("DataSeparation", "РазделениеДанных");
	Terms.Insert("ChangeType", "ВидИзменения");
	Terms.Insert("OpenIDAuthentication", "АутентификацияOpenID");
	Terms.Insert("OpenIDConnectAuthentication", "АутентификацияOpenIDConnect");  
	Terms.Insert("AccessTokenAuthentication", "АутентификацияТокеномДоступа");
	Terms.Insert("QRCodeAuthentication", "АутентификацияQRКодом");
	Terms.Insert("UnsafeOperationProtection", "ЗащитаОтОпасныхДействий");
	Terms.Insert("Levels", "Уровни");
	Terms.Insert("SplitPeriod", "ПериодРазделения");
	Terms.Insert("EventLogFormat", "ФорматЖурналаРегистрации");
	Terms.Insert("EventName", "ИмяСобытия");
	Terms.Insert("EventIsLogged", "СобытиеРегистрируется");
	Terms.Insert("Date", "Дата");
	Terms.Insert("LockWaitTime", "ВремяОжиданияБлокировки");
	Terms.Insert("UserPasswordMinLength", "МинимальнаяДлинаПаролейПользователей");
	Terms.Insert("UserPasswordStrengthCheck", "ПроверкаСложностиПаролейПользователей");
	Terms.Insert("UserPasswordMinAge", "МинимальныйСрокДействияПаролейПользователей");
    Terms.Insert("UserPasswordMaxAge", "МаксимальныйСрокДействияПаролейПользователей");
    Terms.Insert("UserPasswordReuseLimit", "ОграничениеПовторенияПаролейПользователейСредиПоследних");
	Terms.Insert("UserPasswordHashAlgorithmType", "ТипАлгоритмаХешированияПаролейПользователей");
	Terms.Insert("UserPasswordExpirationNotificationPeriod", "СрокПредупрежденияОбИстеченииСрокаДействияПаролейПользователей");	
	Terms.Insert("UserPasswordCompromiseCheck", "ПроверкаРаскрытияПаролейПользователей");  
	Terms.Insert("ActionOnUserPasswordRequirementsViolationOnAuthentication", "ДействиеПриНесоответствииПаролейПользователейТребованиямПриАутентификации");	
	Terms.Insert("PasswordMinLength", "МинимальнаяДлинаПаролей");
	Terms.Insert("PasswordStrengthCheck", "ПроверкаСложностиПаролей");
	Terms.Insert("PasswordMinAge", "МинимальныйСрокДействияПаролей");
    Terms.Insert("PasswordMaxAge", "МаксимальныйСрокДействияПаролей");
    Terms.Insert("PasswordReuseLimit", "ОграничениеПовторенияПаролейСредиПоследних");
	Terms.Insert("PasswordExpirationNotificationPeriod", "СрокПредупрежденияОбИстеченииСрокаДействияПаролей");
	Terms.Insert("PasswordCompromiseCheck", "ПроверкаРаскрытияПаролей");  
	Terms.Insert("ActionOnPasswordRequirementsViolationOnAuthentication", "ДействиеПриНесоответствииПаролейТребованиямПриАутентификации"); 
	Terms.Insert("PassiveSessionHibernateTime", "ВремяЗасыпанияПассивногоСеанса");
	Terms.Insert("HibernateSessionTerminateTime", "ВремяЗавершенияСпящегоСеанса");
	Terms.Insert("InactivityTimeForTerminateSessionNotification", "ВремяПредупрежденияОЗавершенииСеансаПриБездействии"); 
	Terms.Insert("InactivityTimeForTerminateSession", "ВремяЗавершенияСеансаПриБездействии");
	Terms.Insert("SecondAuthenticationFactorSettingsTemplateName", "ИмяШаблонаНастройкиВторогоФактораАутентификации");
	Terms.Insert("SecondAuthenticationFactorSettings", "НастройкиВторогоФактораАутентификации");
	Terms.Insert("SecondAuthenticationFactorSettingsProcessing", "ОбработкаНастроекВторогоФактораАутентификации");
	Terms.Insert("PasswordHashAlgorithmType", "ТипАлгоритмаХешированияПароля");
	Terms.Insert("UseNextIfFailed", "ИспользоватьСледующуюПриОшибке");
	Terms.Insert("DontUse", "НеИспользовать");
	Terms.Insert("ExternalIntegrationServiceAddress", "АдресВнешнегоСервисаИнтеграции");
	Terms.Insert("ExternalIntegrationServiceUserName", "ИмяПользователяВнешнегоСервисаИнтеграции",);
	Terms.Insert("UserName", "ИмяПользователя");
	Terms.Insert("ExternalIntegrationServiceUserPasswordChanged", "ПарольПользователяВнешнегоСервисаИнтеграцииИзменен");
	Terms.Insert("ExternalIntegrationServiceUserPasswordIsSet", "ПарольПользователяВнешнегоСервисаИнтеграцииУстановлен");
	Terms.Insert("Active", "Активность");
	Terms.Insert("ShowHelpHyperlink", "ОтображатьГиперссылкуПомощи");
	Terms.Insert("HelpURL", "НавигационнаяСсылкаПомощи");
	Terms.Insert("PasswordRecoveryMethod", "СпособВосстановленияПароля");
	Terms.Insert("PasswordRecoveryURL", "НавигационнаяСсылкаВосстановленияПароля");
	Terms.Insert("VerificationCodeLength", "ДлинаКодаПодтверждения");
	Terms.Insert("MaxUnsuccessfulVerificationCodeValidationAttemptsCount", "МаксимальноеКоличествоНеуспешныхПопытокПроверкиКодаПодтверждения");
	Terms.Insert("VerificationCodeRefreshRequestLockDuration", "ДлительностьБлокировкиЗапросаОбновленияКодаПодтверждения");    
	Terms.Insert("VerificationCodeEffectivePeriod", "СрокДействияКодаПодтверждения"); 
	Terms.Insert("PasswordRecoverySMTPSecureAuthenticationOnly", "ТолькоЗащищеннаяАутентификацияSMTPВосстановленияПароля");
	Terms.Insert("PasswordRecoveryTokenAuthenticationWhenSendingVerificationCode", "АутентификацияПоТокенуПриОтправкеКодаПодтвержденияВосстановленияПароля");   
	Terms.Insert("PasswordRecoveryAccessTokenChanged", "ТокенДоступаВосстановленияПароляИзменен");
	Terms.Insert("SMTPServerAddress", "АдресСервераSMTP");
	Terms.Insert("SMTPUser", "ПользовательSMTP");
	Terms.Insert("SMTPPassword", "ПарольSMTP");
	Terms.Insert("SMTPPasswordChanged", "ПарольSMTPИзменен");
	Terms.Insert("SMTPPort", "ПортSMTP");  
	Terms.Insert("PasswordRecoveryFrom", "ОтправительВосстановленияПароля");
	Terms.Insert("SenderName", "ИмяОтправителя");
	Terms.Insert("Header", "Заголовок");
	Terms.Insert("HTMLMailText", "ТекстCообщенияHTML");
	Terms.Insert("HTMLMessageText", "ТекстCообщенияHTML");
	Terms.Insert("UseSSL", "ИспользоватьSSL");
	Terms.Insert("EmailAuthenticationMethod", "СпособАутентификацииЧерезЭлектроннуюПочту"); 
	Terms.Insert("EmailAuthenticationVerificationCodeLength", "ДлинаКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationMaxUnsuccessfulVerificationCodeValidationAttemptsCount", "МаксимальноеКоличествоНеуспешныхПопытокПроверкиКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationVerificationCodeRefreshRequestLockDuration", "ДлительностьБлокировкиЗапросаОбновленияКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationVerificationCodeEffectivePeriod", "СрокДействияКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationSMTPSecureAuthenticationOnly", "ТолькоЗащищеннаяАутентификацияSMTPАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationTokenAuthenticationWhenSendingVerificationCode", "АутентификацияПоТокенуПриОтправкеКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");   
	Terms.Insert("EmailAuthenticationAccessTokenChanged", "ТокенДоступаАутентификацииЧерезЭлектроннуюПочтуИзменен");
    Terms.Insert("EmailAuthenticationVerificationCodeAlphabet", "АлфавитКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationSMTPServerAddress", "АдресСервераSMTPАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationSMTPUser", "ПользовательSMTPАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationSMTPPassword", "ПарольSMTPАутентификацииЧерезЭлектроннуюПочту");  
	Terms.Insert("EmailAuthenticationSMTPPasswordChanged", "ПарольSMTPАутентификацииЧерезЭлектроннуюПочтуChanged");
	Terms.Insert("EmailAuthenticationSMTPPort", "ПортSMTPАутентификацииЧерезЭлектроннуюПочту"); 
	Terms.Insert("EmailAuthenticationFrom", "ОтправительАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationSenderName", "ИмяОтправителяАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationHeader", "ЗаголовокАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationHTMLMessageText", "ТекстCообщенияHTMLАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("EmailAuthenticationUseSSLWhenSendingVerificationCode", "ИспользоватьSSLПриОтправкеКодаПодтвержденияАутентификацииЧерезЭлектроннуюПочту");
	Terms.Insert("UseStandardPasswordCompromiseCheckList", "ИспользоватьСтандартныйСписокПроверкиРаскрытияПароля");	
	Terms.Insert("UseSpecifiedPasswordCompromiseCheckList", "ИспользоватьЗаданныйСписокПроверкиРаскрытияПароля");	
	Terms.Insert("UsePasswordCompromiseCheckService", "ИспользоватьСервисПроверкиРаскрытияПароля");	
	Terms.Insert("PasswordCompromiseCheckServiceURL", "АдресСервисаПроверкиРаскрытияПароля");	
	Terms.Insert("PasswordCompromiseCheckServiceRequestTimeout", "ТаймаутЗапросаСервисаПроверкиРаскрытияПароля");
	Terms.Insert("IgnorePasswordCompromiseCheckServiceErrors", "ИгнорироватьОшибкиСервисаПроверкиРаскрытияПароля");	
	Terms.Insert("DebugServerUser", "ПользовательСервераОтладки");
	Terms.Insert("DebugTargetType", "ТипПредметаОтладки");
	Terms.Insert("Expression", "Выражение");
	Terms.Insert("ValuesCountAfterUpdate", "КоличествоЗначенийПослеИзменения"); 
	
	Terms.Insert("Rights", "Права");
	
	// Информационная база. Изменение административных параметров. _$InfoBase$_.AdministrationParametersChange
	Terms.Insert("DatabaseName", "ИмяБазыДанных");
	Terms.Insert("DatabaseServer", "СерверБазДанных");
	Terms.Insert("DBMS", "СУБД");    
	Terms.Insert("DatabaseUser", "ПользовательБазыДанных");
	Terms.Insert("LockBeginTime", "ВремяНачалаБлокировки");
	Terms.Insert("LockEndTime", "ВремяОкончанияБлокировки");
	Terms.Insert("LockMessage", "СообщениеБлокировки");
	Terms.Insert("LockParameter", "ПараметрБлокировки");
	Terms.Insert("SessionsLockEnabled", "ВключенаБлокировкаНачалаСеансов");
	Terms.Insert("SessionsLockEnabled", "ВключенаБлокировкаНачалаСеансов");
	Terms.Insert("SessionStartPermissionCode", "КодРазрешенияНачалаСеансов");
	Terms.Insert("ExternalSessionManagementConnectionString", "СтрокаПараметровВнешнегоУправленияСеансами");
	Terms.Insert("ExternalSessionManagementRequired", "ОбязательноеИспользованиеВнешнегоУправленияСеансами");
	Terms.Insert("AllowLicenseDistribution", "РазрешитьВыдачуЛицензий");
	Terms.Insert("SafeModeSecurityProfile", "ПрофильБезопасностиБезопасногоРежима");
	Terms.Insert("LockScheduledJobs", "БлокировкаРегламентныхЗаданий");
	Terms.Insert("ConnectionsSecurityLevel", "УровеньБезопасностиСоединений");
	Terms.Insert("SecurityProfile", "ПрофильБезопасности");
	Terms.Insert("Description", "Описание");
	Terms.Insert("InfoBaseID", "ИдентификаторИнформационнойБазы");
	Terms.Insert("ReserveWorkingProcesses", "РезервированиеРабочихПроцессов");
	Terms.Insert("DisableLocalSpeechToText", "ЗапретитьЛокальноеРаспознаваниеРечи");
	Terms.Insert("ConfigurationUnloadDelayByWorkingProcessWithoutActiveUsers", "ЗадержкаВыгрузкиКонфигурацииРабочимПроцессомБезАктивныхПользователей");
	Terms.Insert("ConfigurationUnloadDelayByWorkingProcessWithoutActiveUsers", "ЗадержкаВыгрузкиКонфигурацииРабочимПроцессомБезАктивныхПользователей");
	Terms.Insert("MinScheduledJobsStartPeriodWithoutActiveUsers", "МинимальныйПериодЗапускаРегламентныхЗаданийБезАктивныхПользователей");
	Terms.Insert("MaxScheduledJobsStartShiftWithoutActiveUsers", "МаксимальныйСдвигЗапускаРегламентныхЗаданийБезАктивныхПользователей");
	
	// Информационная база. Изменение блокировки начала сеансов       
	Terms.Insert("Use", "Установлена");
	Terms.Insert("Begin", "Начало");
	Terms.Insert("End", "Конец");
	Terms.Insert("Message", "Сообщение");
	Terms.Insert("KeyCode", "КодРазрешения");
    Terms.Insert("Parameter", "Параметр"); 
	
	// Информационная база. Изменение региональных установок
	Terms.Insert("LocaleCode", "КодЛокализации");
	Terms.Insert("UseCurrentSessionSettings", "ИспользоватьНастройкиТекущегоСеанса");
	Terms.Insert("NumbersDecimalSeparator", "РазделительДробнойЧастиЧисел");
	Terms.Insert("NumbersDigitGroupSeparator", "РазделительГруппЦифрЧисел");
	Terms.Insert("NumbersDigitGroupFormat", "ФорматГруппировкиЦифрЧисел");
	Terms.Insert("NegativeNumberPresentation", "ПредставлениеОтрицательныхЧисел");
	Terms.Insert("BooleanFalsePresentation", "ПредставлениеБулевоЛожь");
	Terms.Insert("BooleanTruePresentation", "ПредставлениеБулевоИстина");
	Terms.Insert("DatePresentationFormat", "ФорматПредставленияДаты");
	Terms.Insert("TimePresentationFormat", "ФорматПредставленияВремени");
	Terms.Insert("FirstDayOfWeek", "ПервыйДеньНедели");
	
	// Информационная база. Изменение конфигурации  
	Terms.Insert("Vendor", "Вендор");  
	
	// Информационная база. Изменение расширений базы данных
	Terms.Insert("UUID", "УникальныйИдентификатор");
	Terms.Insert("HashSum", "ХешСумма");
	Terms.Insert("Synonym", "Синоним");
	Terms.Insert("SafeMode", "БезопасныйРежим");
	Terms.Insert("Active", "Активно");
	Terms.Insert("Purpose", "Назначение");
	Terms.Insert("UsedInDistributedInfoBase", "ИспользуетсяВРаспределеннойИнформационнойБазе");
	Terms.Insert("Scope", "ОбластьДействия");
	Terms.Insert("DefaultRoles", "ОсновныеРоли");
	Terms.Insert("UseDefaultRolesForAllUsers", "ИспользоватьОсновныеРолиДляВсехПользователей");
	
	// Сеанс. Внешняя обработки и внешние отчеты
	Terms.Insert("Path", "Путь");
	Terms.Insert("LanguageCode", "КодЯзыка");
	
	// Сеанс. Внешние компоненты
	Terms.Insert("Name", "Имя");
	Terms.Insert("Location", "Местоположение");
	Terms.Insert("Type", "Тип");
	Terms.Insert("AttachmentType", "ТипПодключения"); 
	
	// Инфобаза. Изменение области
	Terms.Insert("Parameters", "Параметры");
	Terms.Insert("ExclusiveMode", "МонопольныйРежим");
	Terms.Insert("AllowTerminationAtSessionStart", "РазрешитьЗавершатьПриНачалеСеанса");      
	
	// Инфобаза. Профили безопасности
	Terms.Insert("АдминистраторКластера", "ClusterAdministrator");
	Terms.Insert("ПолныйДоступКФайловойСистеме", "FileSystemFullAccess");
	Terms.Insert("ПолныйДоступКCOMОбъектам", "COMObjectFullAccess");
	Terms.Insert("ПолныйДоступКВнешнимКомпонентам", "AddInFullAccess");
	Terms.Insert("ПолныйДоступКВнешнимМодулям", "ExternalModuleFullAccess");
	Terms.Insert("ПолныйДоступКВнешнимПриложениям", "ExternalApplicationsFullAccess");
	Terms.Insert("ПолныйДоступКИнтернетРесурсам", "InternetResourcesFullAccess");
	Terms.Insert("ДоступККриптографии", "CryptoAvailable");
	Terms.Insert("ДоступныеДляРасширенияМодули", "ModulesAvailableForExtension");
	Terms.Insert("НедоступныеДляРасширенияМодули", "ModulesNotAvailableForExtension");
	Terms.Insert("РазрешитьУстановкуПривилегированногоРежима", "PrivilegedModeAllowed");
	Terms.Insert("РазрешитьРасширениеПравДоступа", "AllowAccessRightsExtension");
	Terms.Insert("РолиОграничивающиеРасширениеПравДоступа", "AccessRightsExtensionLimitingRoles");
	Terms.Insert("ПрофильБезопасногоРежима", "SafeModeProfile");
	Terms.Insert("РазрешитьВыполнениеВнешнегоКодаВНебезопасномРежиме", "AllowExternalCodeExecutionInUnsafeMode");
	Terms.Insert("РолиПривилегированногоРежима", "PrivilegedModeRoles");
	Terms.Insert("РазрешенныеВнешниеКомпоненты", "AllowedAddIns");
	Terms.Insert("РазрешенныеВнешниеПриложения", "AllowedExternalApplications");
	Terms.Insert("РазрешенныеCOMКлассы", "AllowedCOMClass");
	Terms.Insert("РазрешенныеИнтернетРесурсы", "AllowedInternetResources");
	Terms.Insert("РазрешенныеВнешниеМодули", "AllowedExternalModules");
	Terms.Insert("РазрешенныеВиртуальныеКаталоги", "AllowedVirtualDirectories");
	Terms.Insert("СтрокаКоманды", "CommandString");
	Terms.Insert("ИмяКомпьютера", "ComputerName");
	Terms.Insert("ИмяФайла", "FileName");
	Terms.Insert("УникальныйИдентификаторОбъекта", "ObjectUUID");
	Terms.Insert("Адрес", "Address");
	Terms.Insert("Протокол", "Protocol");
	Terms.Insert("Псевдоним", "Alias");
	Terms.Insert("ЧтениеРазрешено", "ReadingAllowed");
	Terms.Insert("ЗаписьРазрешена", "WritingAllowed");

	Return Terms;

EndFunction

#EndRegion 

#EndRegion 