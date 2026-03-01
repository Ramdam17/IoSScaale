import Foundation

struct AppStrings {
    let language: AppLanguage

    // MARK: - ParticipantCodeView
    var participantCodeTitle: String      { l("Code participant",       "Participant code") }
    var participantCodeSubtitle: String   { l("Entrez votre identifiant pour cette session", "Enter your identifier for this session") }
    var participantCodePlaceholder: String { l("Entrer le code...",    "Enter code...") }
    var continueButton: String            { l("Continuer",             "Continue") }
    var guestButton: String               { l("Invité",                "Guest") }

    // MARK: - MeasurementView
    var measurementInstruction: String    { l("Parmi ces images, laquelle représente le mieux ce que tu as vécu avec l'autre pendant cette activité ?",
                                             "Which of these images best represents what you experienced with the other person during this activity?") }
    var saveMeasurement: String           { l("Enregistrer",           "Save measurement") }
    var cancelButton: String              { l("Annuler",               "Cancel") }
    var noSelection: String               { l("Aucune sélection",      "No selection") }
    var noSelectionDetail: String         { l("Veuillez sélectionner une image avant d'enregistrer.", "Please select an image before saving.") }

    // MARK: - Circle labels (inside circles)
    var selfLabel: String                 { l("Moi",                   "Self") }
    var otherLabel: String                { l("L'autre",               "Other") }

    // MARK: - SessionView
    var saveSession: String               { l("Sauvegarder la session","Save session") }
    var newMeasurement: String            { l("Nouvelle mesure",       "New measurement") }
    var endTest: String                   { l("Terminer le test",      "End test") }
    var backButton: String                { l("Retour",                "Back") }
    var testModeLabel: String             { l("Mode test",             "Test mode") }
    var recordingLabel: String            { l("Enregistrement",        "Recording") }
    var discardSessionTitle: String       { l("Abandonner la session ?","Discard session?") }
    var discardSessionMessage: String     { l("Toutes les mesures seront perdues.", "All measurements will be lost.") }
    var discardButton: String             { l("Abandonner",            "Discard") }
    var sessionSavedTitle: String         { l("Session sauvegardée",   "Session saved") }
    var sessionSavedMessage: String       { l("Vos mesures ont été enregistrées.", "Your measurements have been saved.") }
    var undoButton: String                { l("Annuler",               "Undo") }
    var measurementCount: String          { l("mesures",               "measurements") }

    // MARK: - HistoryView
    var sessionsTitle: String             { l("Sessions",              "Sessions") }
    var exportAll: String                 { l("Tout exporter",         "Export all") }
    var noSessionsYet: String             { l("Pas encore de sessions","No sessions yet") }
    var noSessionsDetail: String          { l("Démarrez un enregistrement pour voir vos sessions ici.", "Start a recording to see your sessions here.") }

    // MARK: - SessionDetailView
    var sessionLabel: String              { l("Session",               "Session") }
    var measurementsSection: String       { l("Mesures",               "Measurements") }
    var closeButton: String               { l("Fermer",                "Close") }
    var exportButton: String              { l("Exporter",              "Export") }
    var valueLabel: String                { l("Valeur",                "Value") }

    // MARK: - MainMenuView
    var viewTitle: String                 { l("Voir",                  "View") }
    var viewSubtitle: String              { l("Parcourir les sessions passées et exporter les données", "Browse past sessions and export data") }
    var testTitle: String                 { l("Test",                  "Test") }
    var testSubtitle: String              { l("S'entraîner avec l'échelle avant d'enregistrer", "Practice with the scale before recording") }
    var recordTitle: String               { l("Enregistrer",           "Record") }
    var recordSubtitle: String            { l("Démarrer une nouvelle session de mesure", "Start a new measurement session") }
    var welcomeMessage: String            { l("Bienvenue",             "Welcome") }

    // MARK: - SettingsView
    var settingsTitle: String             { l("Réglages",              "Settings") }
    var languageSection: String           { l("Langue",                "Language") }
    var themeSection: String              { l("Thème",                 "Theme") }
    var deviceSection: String             { l("Appareil",              "Device") }
    var deviceCustomIdLabel: String       { l("Identifiant personnalisé", "Custom identifier") }
    var deleteDataButton: String          { l("Supprimer toutes les données", "Delete all data") }
    var deleteDataConfirmTitle: String    { l("Supprimer toutes les données ?", "Delete all data?") }
    var deleteDataConfirmMessage: String  { l("Cette action est irréversible.", "This action cannot be undone.") }
    var deleteButton: String              { l("Supprimer",             "Delete") }
    var pinSection: String                { l("Sécurité",              "Security") }
    var setPINButton: String              { l("Définir le PIN",        "Set PIN") }
    var changePINButton: String           { l("Modifier le PIN",       "Change PIN") }
    var cloudKitSection: String           { l("iCloud",                "iCloud") }
    var signOutButton: String             { l("Se déconnecter",        "Sign out") }
    var signOutConfirmTitle: String       { l("Se déconnecter ?",      "Sign out?") }
    var removePINButton: String           { l("Supprimer le PIN",      "Remove PIN") }
    var noPINSet: String                  { l("Aucun PIN défini",      "No PIN set") }
    var currentPINLabel: String           { l("PIN actuel",            "Current PIN") }
    var dataSection: String               { l("Données",               "Data") }

    // MARK: - PINEntryView
    var createPINTitle: String            { l("Créer un PIN",          "Create PIN") }
    var confirmPINTitle: String           { l("Confirmer le PIN",      "Confirm PIN") }
    var enterPINTitle: String             { l("Entrer le PIN",         "Enter PIN") }
    var choosePINHint: String             { l("Choisissez un PIN à 4 chiffres", "Choose a 4-digit PIN") }
    var confirmPINHint: String            { l("Entrez à nouveau le même PIN", "Enter the same PIN again") }
    var pinMismatch: String               { l("Les PINs ne correspondent pas. Réessayez.", "PINs don't match. Try again.") }
    var incorrectPIN: String              { l("PIN incorrect. Réessayez.", "Incorrect PIN. Try again.") }
    var tooManyAttempts: String           { l("Trop de tentatives.",   "Too many attempts.") }
    func attemptsRemaining(_ n: Int) -> String {
        l("\(n) tentative(s) restante(s)", "\(n) attempt(s) remaining")
    }

    // MARK: - Helper
    private func l(_ fr: String, _ en: String) -> String {
        language == .french ? fr : en
    }
}

extension LanguageService {
    var s: AppStrings { AppStrings(language: current) }
}
