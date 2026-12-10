import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mbtools/mbtools.dart';
// import 'package:mbnotificationtools/mbnotificationtools.dart';
import 'package:mbtools_display/mytheme.dart';

const appName = "mbTools Sample";

Future main() async {
  // Configurations de l'application
  WidgetsFlutterBinding.ensureInitialized();

  ///
  /// Couleurs
  ///
  ToolsConfigApp.appPrimaryColor = const Color(0xFFC5DBDE);
  ToolsConfigApp.appSecondaryColor = const Color(0xFF5B8AD2);

  ///
  /// Configurations init
  ///
  ToolsConfigApp.appName = appName;
  await ToolsConfigApp.initSettings(defaults: {
    // -------------------------------------------------------------------------
    // - Thème de l'application
    // -------------------------------------------------------------------------
    appThemeConfigKey: "Orange",
    appThemeConfigDarkKey: false,

    // -------------------------------------------------------------------------
    // - Configuration de l'application
    // -------------------------------------------------------------------------
    "mypassword": ToolsHelpers.generatePassword(
      length: 42,
      removeAmbigousItems: true,
      upperCase: true,
    ),

    "updates_beta_enabled": false, // indique si les mises à jour beta sont autorisées
    "updates_auto_enabled": true, // indique si les mises à jour sont checkés automatiquement
  });

  // ajustements supplémentaires
  ToolsConfigApp.logger.level = LogLevel.trace;

  // tests prefs
  const String keyStore = "__oopslala";
  const String keyStoreString = "__oopslala_string";

  // ToolsConfigApp.preferences.set(keyStore); // to remove it
  ToolsConfigApp.logger.i("Test prefs: ${ToolsConfigApp.preferences.get(keyStore)}");
  ToolsConfigApp.logger.i("Test prefs type: ${ToolsConfigApp.preferences.getStringList(keyStore).runtimeType}");

  List<String> purchases = ToolsConfigApp.preferences.getStringList(keyStore) ?? [];
  ToolsConfigApp.logger.i("1: purchases($keyStore): $purchases");

  String objectId = "Test_${DateTime.now().millisecondsSinceEpoch}";
  purchases.add(objectId);
  ToolsConfigApp.preferences.set(keyStoreString, objectId);

  String objectId2 = "Test2_${DateTime.now().millisecondsSinceEpoch}";
  purchases.add(objectId2);

  ToolsConfigApp.preferences.set(keyStore, purchases);

  purchases = ToolsConfigApp.preferences.getStringList(keyStore) ?? [];
  ToolsConfigApp.logger.i("2: purchases($keyStore): $purchases / first: ${purchases.first}");
  ToolsConfigApp.logger.i("3: object($keyStoreString): ${ToolsConfigApp.preferences.get(keyStoreString)}");

  ///
  /// Configuration des notifications desktop
  ///
  /*
  await DesktopNotifications.initNotificationSystem();
  Future.delayed(const Duration(seconds: 5), () async {
    // affichage d'une notification système
    ToolsConfigApp.logger.i("User show DesktopNotifications!");

    if (ToolsConfigApp.isDesktopApplication) {
      DesktopNotifications.displayNotification(
        title: appName,
        body: "It's Ok for me for 3 seconds!",
        onNotificationClick: () {
          ToolsConfigApp.logger.i("User click on DesktopNotifications!");
        },
        timeout: const Duration(seconds: 3),
      );
    } else {
      mbNotifications t = mbNotifications("mipmap/ic_launcher");
      await t.sendBasicMessage(appName, "It's Ok for me!", "payload");
    }

    // divers
    ToolsConfigApp.logger.i("Log: filepath: ${ToolsConfigApp.logger.pathname}");
    ToolsConfigApp.logger.i(
        "Config: Secret-Key: ${ToolsConfigApp.preferences.getCurrentUserSecretKey()}");
    ToolsConfigApp.logger.i(
        "Config: mypassword: ${ToolsConfigApp.preferences.get("mypassword")}");
  });

   */

  ///
  /// Configuration de la mise à jour de l'application
  ///
  AppUpdateChecker.init(
    navigatorKey: ToolsConfigApp.appNavigatorKey,
    // jsonUrl: "http://127.0.0.1/mbtools-update.json",
    jsonUrl: "https://raw.githubusercontent.com/mickbad/flutter_mbtools/refs/heads/main/flutter_mbtools_updater.json",
    beta: ToolsConfigApp.preferences.get("updates_beta_enabled", false) as bool,
    autoStartCheck: ToolsConfigApp.preferences.get("updates_auto_enabled", false) as bool,
    lang: "fr",

    // on télécharge et on exécute le fichier de mise à jour
    onJsonDownloadResults: (results) async {
      ToolsConfigApp.logger.i("Update found in \"${results.url}\"");

      // demande confirmation de la mise à jour
      final confirm = await ToolsHelpers.showConfirmDialog(
        message: 'Update downloaded, execute?\n\nThe application will be closed while the update is installed.',
        validTextLabel: "Launch update",
        cancelTextLabel: "Cancel",
      );
      if (!confirm) return;

      // procédure d'installation
      try {
        if (Platform.isLinux) {
          // demande de sauvegarde du fichier téléchargé
          await results.askToSaveDestination();
        }

        else {
          // plateforme pouvant exécuter un fichier d'installation
          // exécution du fichier de mise à jour
          await results.saveAndExecute(
            quitSoftware: true, // default: true
            delayQuit: const Duration(milliseconds: 1520), // default: 2 seconds
          );
        }

      } catch (e) {
        ToolsConfigApp.logger.e("Updater Error: ${e.toString()}");

        try {
          ToolsHelpers.showSnackbarContext(
            "Updater Error: ${e.toString()}",
            success: false,
          );
        } catch(_) {}
      }
    }
  );

  /*
  Exemple fichier json update
  [
    {
      "version": "2.5.0+2",
      "mandatory": false,
      "beta": false,
      "title": "Update 2.5.0",
      "message": {
        "fr": "Correction de bugs et nouvelles fonctionnalités.",
        "en": "New features and bug fixes."
      },
      "url": {
        "macos": "https://github.com/mickbad/",
        "linux": "https://github.com/mickbad/",
        "windows": "https://github.com/mickbad/"
      }
    }
  ]
   */

  // AppUpdateChecker.textUpdateAvailable = allTranslations.text("update_manager_new_available");
  // AppUpdateChecker.textLater = allTranslations.text("update_manager_dialog_later");
  // AppUpdateChecker.textUpdate = allTranslations.text("update_manager_dialog_update");
  // AppUpdateChecker.textCurrentVersion = allTranslations.text("update_manager_current_version");
  // AppUpdateChecker.textBetaLabel = allTranslations.text("update_manager_display_beta");

  // version courante
  final (_, versionString) = await AppUpdateChecker.getCurrentVersion();
  ToolsConfigApp.logger.i("** Current version: $versionString");

  ///
  /// Configuration de la fenêtre
  ///
  await ToolsConfigApp.configureDesktopWindow(
    appName: appName,
    setIconAppBadgeText: "0",
  );

  // démarrage de l'application
  runApp(const ProviderScope(
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    /*
     -> Méthode normale

    return MaterialApp(
      navigatorKey: ToolsConfigApp.appNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: appName,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MainApp(),
    );
    */

    /*
     -> Méthode avec riverpod pour gérer le thème
    */
    // démarrage de l'application
    return Consumer(
      builder: (context, ref, _) {
        // Récupération et application du thème de l'application
        final themeData = ref.watch(appThemeProvider);

        final Widget app = MaterialApp(
          navigatorKey: ToolsConfigApp.appNavigatorKey,
          debugShowCheckedModeBanner: false,
          theme: themeData,
          showPerformanceOverlay: false,
          title: appName,
          home: const MainApp(),
        );

        return ToolsConfigApp.desktopWindowSizeObserver(
          app: app,
          onChangeWindowSize: (newSize) {
            ToolsConfigApp.logger.t("Nouvelle taille de fenêtre : $newSize");
          },
        );
      },
    );
  }
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  // controleur de lien pour les menus
  final BackgroundOpenLinkController backgroundOpenLinkController =
      BackgroundOpenLinkController(
    zoomFactor: 12.0,
    duration: 300,
  );

  // flag
  bool animateBackground = true;
  String currentThemeName = "";

  // controleurs
  final CustomModalSheetController modalGeneralController =
      CustomModalSheetController();
  final CustomModalSheetController modalSheetController =
      CustomModalSheetController();
  final CustomIconButtonController customIconButtonController =
      CustomIconButtonController();
  TextEditingController txtButtonController = TextEditingController();
  String txtButtonContent = "";

  @override
  void initState() {
    super.initState();
    currentThemeName = ToolsThemeApp.currentThemeName;
  }

  @override
  void dispose() {
    txtButtonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // dimensions
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    final dialogGeneralWidth = width * .85;
    const dialogGeneralHeightActionButtons = 40.0;
    const dialogGeneralBorderRadius = 20.0;

    // Affichage du menu de la page
    Widget menuDisplayWidget = ExtendedContainerContent(
      width: width,
      height: height,
      imageAnimate: animateBackground,
      imageAsset: "assets/images/foret-fees-nuit.png",
      imageGyroscopeAnimate: false,
      contentBackgroundColor: Colors.black.withValues(alpha: 0.3),
      title: appName,
      titleStyle: TextStyle(
        color: ToolsConfigApp.appWhiteColor,
        fontSize: 20.5,
      ),
      subtitle: "Demonstration",
      subtitleStyle: TextStyle(
        color: ToolsConfigApp.appPrimaryColor.lighten(0.2),
        fontSize: 15.5,
      ),
      legend: ToolsConfigApp.appCopyrightName,
      bottomActions: <Widget>[
        // affichage du popup bottom sheet
        IconButton(
          onPressed: () {
            SoundFx.playUserDisconnected();
            CustomSheetModal.bottomSheet(
              context,
              controller: modalSheetController,
              title: "Modal window",
              titleStyle: TextStyle(color: ToolsConfigApp.appPrimaryColor),
              widthFactor: 0.85,
              childPadding:
                  const EdgeInsets.only(left: 20.0, right: 20.0, top: 10.0),
              titleWidgetLeading: [
                GestureDetector(
                  onTap: () {
                    modalSheetController.closeDialog();
                  },
                  child: Icon(
                    Icons.roundabout_left,
                    color: ToolsConfigApp.appYellowColor,
                  ),
                ),
              ],
              titleWidgetTrailing: [
                const Text("1", style: TextStyle(color: Colors.white)),
                const Text("2", style: TextStyle(color: Colors.white)),
                Icon(
                  Icons.arrow_circle_left_outlined,
                  color: ToolsConfigApp.appInvertedColor,
                ),
                const Text("3", style: TextStyle(color: Colors.white)),
              ],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 30,
                children: [
                  Image.network(
                      "https://placehold.co/1600x600/0f789c/E7E7E7.png?text=mbTools+:+${ToolsHelpers.generatePassword(
                    length: 12,
                    upperCase: true,
                    removeAmbigousItems: true,
                  )}"),
                  Text(
                    "Network image demonstration",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          // couleur plus prononcée (plus clair ou plus foncé)
                          color: ToolsConfigApp.appPrimaryColor
                              .slightlyContrastedColor(0.2),
                        ),
                  ),

                  ///
                  /// Markdown View
                  ///
                  const CustomMarkdownText(
                    text: '''
# Title 1

## Title 2

This is a paragraph.

- list one
- list two
- list three

[https://github.com/mickbad](https://github.com/mickbad)
                    ''',
                  ),
                ],
              ),
            );
          },
          icon: Icon(
            Icons.arrow_circle_up_outlined,
            color: ToolsConfigApp.appInvertedColor,
          ),
        ),

        // affichage du popup general
        IconButton(
          onPressed: () {
            SoundFx.playUserDisconnected();
            CustomSheetModal.generalDialog(
              context,
              controller: modalGeneralController,
              alignmentBox: Alignment.topRight,
              isDismissible: true,
              title: "Modal window",
              titleStyle: TextStyle(color: ToolsConfigApp.appPrimaryColor),
              backgroundColorTitleBox: ToolsConfigApp.appBlueColor.darken(),
              // widthXFactor: 0.85,
              width: dialogGeneralWidth,
              height: 400,
              borderRadiusModal:
                  BorderRadius.circular(dialogGeneralBorderRadius),
              backgroundColorModal: ToolsConfigApp.appBlueColor.lighten(0.01),
              childPadding:
                  const EdgeInsets.only(left: 20.0, right: 20.0, top: 10.0),
              titleWidgetLeading: [
                GestureDetector(
                  onTap: () {
                    modalGeneralController.closeDialog();
                  },
                  child: Icon(
                    Icons.roundabout_left,
                    color: ToolsConfigApp.appYellowColor,
                  ),
                ),
              ],
              titleWidgetTrailing: [
                const Text("1", style: TextStyle(color: Colors.white)),
                const Text("2", style: TextStyle(color: Colors.white)),
                Icon(
                  Icons.arrow_circle_left_outlined,
                  color: ToolsConfigApp.appInvertedColor,
                ),
                const Text("3", style: TextStyle(color: Colors.white)),
              ],
              heightActionButtons: dialogGeneralHeightActionButtons,
              actionButtons: [
                // Bouton J'accepte
                GestureDetector(
                  onTap: () {
                    debugPrint("J'accepte");
                    ToolsHelpers.showSnackbarContext(
                      "J'accepte",
                      isDismissible: true,
                      blockBackgroundInteraction: true,
                      onClose: () => Navigator.pop(context),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: ToolsConfigApp.appGreenColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(dialogGeneralBorderRadius),
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        "J'ACCEPTE",
                        style: TextStyle(
                          color: ToolsConfigApp.appInvertedColor,
                          fontSize: 15.0,
                        ),
                      ),
                    ),
                  ),
                ),

                // une icône
                IconButton(
                  onPressed: () {
                    customIconButtonController.activateButton();
                  },
                  icon: const Icon(Icons.add_reaction, size: 20),
                ),

                // Bouton Je refuse
                GestureDetector(
                  onTap: () {
                    debugPrint("Je refuse");
                    ToolsHelpers.showSnackbarContext(
                      "Je refuse",
                      success: false,
                      isDismissible: false,
                      blockBackgroundInteraction: true,
                      onClose: () => Navigator.pop(context),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: ToolsConfigApp.appAlertColor,
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(dialogGeneralBorderRadius),
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        "JE REFUSE",
                        style: TextStyle(
                          color: ToolsConfigApp.appInvertedColor,
                          fontSize: 15.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              // contenu
              child: Column(
                children: [
                  const Text(
                    "Hello World",
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Code Coupon
                  if (txtButtonContent.isNotEmpty) ...[
                    Text(
                      txtButtonContent,
                      style: const TextStyle(
                        fontSize: 40.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],

                  // bouton d'accueil
                  CustomIconButton(
                    controller: customIconButtonController,
                    icon: Icon(
                      Icons.check,
                      color: ToolsConfigApp.appWhiteColor,
                    ),
                    showGlowBorder: true,
                    onActionButton: () async {
                      ToolsHelpers.showSnackbarContext("Welcome here !");
                      setState(() {
                        txtButtonContent = "CLICKED !";
                      });
                    },
                    text: "Click me, please!",
                  ),
                  const SizedBox(height: 20),

                  // bouton de zone de texte
                  CustomIconButton(
                    height: 45,
                    icon: Icon(
                      Icons.question_answer_rounded,
                      color: ToolsConfigApp.appPrimaryColor,
                    ),
                    iconBackgroundColor: ToolsConfigApp.appGreenColor,
                    onActionButton: () async {
                      final String text = txtButtonController.text;
                      ToolsHelpers.showSnackbarContext("You write: $text!");
                    },
                    textFieldEnabled: true,
                    textFieldController: txtButtonController,
                    textFieldHintText: "Saisir un texte",
                    textFieldPadding: const EdgeInsets.only(
                      left: 10.0,
                      top: 0.0,
                    ),
                    textFieldStyle: TextStyle(
                      color: ToolsConfigApp.appGreenColor,
                    ),
                    textFieldOnChanged: (value) {
                      // traitement du texte
                      String text = ToolsHelpers.textOnlyAlphanumeric(
                        value,
                        keepSpace: false,
                        uppercase: true,
                      );
                      setState(() {
                        txtButtonContent = text;
                      });

                      // retour pour traitement
                      return text;
                    },
                    textFieldOnBeforeSubmitted: (value) => ToolsConfigApp.logger
                        .t("Validation du champ coupon \"$value\" pour l'utilisateur"),
                    onActionButtonValidator: () =>
                        txtButtonController.text.isNotEmpty,
                  ),
                ],
              ),
            );
          },
          icon: Icon(
            Icons.arrow_circle_up_outlined,
            color: ToolsConfigApp.appYellowColor,
          ),
        ),

        // affichage du File-picker
        IconButton(
          onPressed: () async {
            SoundFx.playUserDisconnected();

            // lecture des fichiers
            final files = await ToolsHelpers.userSimpleLoadFilesDialog();
            for (final Map<String, dynamic> file in files) {
              ToolsConfigApp.logger.i("- File ${file["name"]}");
              ToolsConfigApp.logger
                  .i("  size: ${file["size"]} octets, ${file["size_human"]}");
              ToolsConfigApp.logger.i("  path: ${file["path"]}");
              ToolsConfigApp.logger.i("  extension: ${file["extension"]}");
              ToolsConfigApp.logger.i("  xfile: ${file["xfile"]}");
              ToolsConfigApp.logger.i("  mime-type: ${file["xfile"].mimeType}");
            }

            // écriture
            final fileoutput = await ToolsHelpers.userSimpleSaveFileDialog(
              fileName: "output.wav",
              lockParentWindow: true,
            );
            if (fileoutput != null) {
              ToolsConfigApp.logger.i("- File output: $fileoutput");
            }
          },
          icon: Icon(
            Icons.arrow_circle_up_outlined,
            color: ToolsConfigApp.appBlueColor,
          ),
        ),
      ],
      topActions: <Widget>[
        IconButton(
            onPressed: () {
              setState(() {
                animateBackground = !animateBackground;
              });
              SoundFx.playRemoveItem();

              // notification
              /*
              DesktopNotifications.displayNotification(
                title: "Ave",
                body: "Activation de l'animation : $animateBackground",
                waitBeforeShow: const Duration(seconds: 5),
                timeout: const Duration(seconds: 5),
                actions: ["Revert"],
                onNotificationClickAction: (value) => setState(() {
                  animateBackground = !animateBackground;
                }),
              );
              */
            },
            icon: Icon(
              (animateBackground) ? Icons.pause : Icons.play_arrow,
              color: ToolsConfigApp.appInvertedColor,
            )),
      ],
      controllerOpenLink: backgroundOpenLinkController,
      menus: [
        MenuButtonItem(
          enabled: true,
          heightMenus: 60,
          imageAsset: "assets/images/foret-fees-nuit.png",
          title: "mon titre 1",
          titleStyle: TextStyle(color: ToolsConfigApp.appWhiteColor),
          imageColorBend: Colors.yellowAccent,
          leading: Icon(
            Icons.home,
            color: ToolsConfigApp.appInvertedColor,
          ),
          trailing: Icon(
            Icons.arrow_forward,
            color: ToolsConfigApp.appInvertedColor,
          ),
          onTap: () {
            SoundFx.playUserConnected();
            ToolsHelpers.toastMeWarning(
              context: context,
              message: "Only a warning!",
              showTitle: false,
            );
          },
        ),
        MenuButtonItem(
          enabled: true,
          heightMenus: 60,
          imageAsset: "assets/images/foret-fees-nuit.png",
          title: "mon titre 2",
          titleStyle: TextStyle(color: ToolsConfigApp.appWhiteColor),
          imageColorBend: Colors.red,
          leading: Icon(
            Icons.home,
            color: ToolsConfigApp.appInvertedColor,
          ),
          trailing: Icon(
            Icons.arrow_forward,
            color: ToolsConfigApp.appInvertedColor,
          ),
          onTap: () {
            SoundFx.playAddItem();
            final int i = Random().nextInt(100);
            ToolsConfigApp.setDesktopIconAppBadge(text: "$i");
          },
        ),

        // Changement de thème
        MenuButtonItem(
          enabled: true,
          heightMenus: 60,
          imageAsset: "assets/images/foret-fees-nuit.png",
          title: "Thème : $currentThemeName",
          titleStyle: TextStyle(color: ToolsConfigApp.appWhiteColor),
          imageColorBend: ToolsConfigApp.appPrimaryColor.withValues(alpha: 0.3),
          leading: Icon(
            Icons.colorize,
            color: ToolsConfigApp.appPrimaryColor,
          ),
          trailing: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: ToolsConfigApp.appPrimaryColor,
              border: Border.all(
                color: ToolsConfigApp.appSecondaryColor, // Couleur du contour
                width: 2, // Épaisseur du contour
              ),
              boxShadow: [
                BoxShadow(
                  color: ToolsConfigApp.appThirdColor.withValues(alpha: .5),
                  spreadRadius: 7,
                  blurRadius: 2,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),
          onTap: () {
            // récupération des thèmes disponibles
            final themesAvailable = ToolsThemeApp.primaryColorsListAvailable;

            // Générer un index aléatoire
            Random random = Random();
            int randomIndex = random.nextInt(themesAvailable.length);

            // Récupérer l'élément aléatoire
            String randomTheme = themesAvailable[randomIndex]["desc"];
            ToolsConfigApp.logger.i("Change theme to: $randomTheme");

            // affectation du thème
            ToolsThemeAppRiverpod currentTheme =
                ref.read(appThemeProvider.notifier);
            currentTheme.setTheme(randomTheme);
            setState(() {
              currentThemeName = randomTheme;
            });
          },
        ),
      ],
    );

    // affichage de la fenêtre avec l'observeur de dimensions
    return ToolsConfigApp.desktopWindowSizeObserver(
      app: Scaffold(
        // pour gérer la fenêtre sans bord
        body: ToolsConfigApp.desktopWindowShowAppCaptionIcons(
          body: menuDisplayWidget,
        ),
      ),
      onChangeWindowSize: (newSize) {
        ToolsConfigApp.logger.t("Nouvelle taille de fenêtre : $newSize");
      },
    );
  }
}
