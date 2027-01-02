let
  apolloSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBotkuo1Z6ZbLFhfx7qt7lUS8Kr3xnu1X1fqjlbQ8BLE";
  athenaSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJT+5r75Hg9eTdKGav4SCYUkMPA3gRrrnLMB+IO6sDlk";
  bacchusSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFuipxCcMp+IAh5TegpQxFqxsUHPHys1QxPwLoky7nCd";
  broSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ4GODzTdoSU1RS/1RU+EDZN1TxDYxqRct2q+OeWgv0f";
  febSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBVtyO4NZ3FNrffEJOGLzkVgtgpkMV1ouRkk34GslroU";
  gammalSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF5so/RpIJlRm0pzcpBAvBVT8GyPKK8Qm6aR0lZo1g5B";
  heraSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH/L7HpMOr7L8qDBJRF19lXR90xrn7tHmjhMnQhGGqvO";
  phobosSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPMXN8lpc/JVPwgV9s46o8DbOI0VMd3/x/CbcUdi5XsL";
  zeusSystem = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKv9y2DlGhcZRBxiqo3bmTs2U7LX7y/KC3Dwo07Ywugr";

  yubikeyBalloon = "age1yubikey1qdvytsllgtd9f7t3hth2mkaaqjtkvuz4jg9ge4qj0jzw7wgnhelkuhnn00e";
  yubikeyMeatball = "age1yubikey1q0w88n3xhx6qtz2kvd970vs473mtlv5gkl7e0wn0hfegptupy9366dh2c3p";

  personalSystems = [
    apolloSystem
    bacchusSystem
  ];
  serverSystems = [
    athenaSystem
    broSystem
    febSystem
    heraSystem
    phobosSystem
    zeusSystem
  ];
  thirdPartySystems = [
    gammalSystem
  ];
  yubikeys = [
    yubikeyBalloon
    yubikeyMeatball
  ];
  allSystems = personalSystems ++ serverSystems ++ thirdPartySystems;

  mkSystem =
    dir: publicKeys: files:
    builtins.foldl' (
      acc: file:
      let
        filePrefix = if dir == null then "" else "${dir}/";
      in
      acc
      ++ [
        {
          name = "${filePrefix}${file}.age";
          value = {
            # always have yubikeys as backup
            publicKeys = publicKeys ++ yubikeys;
          };
        }
      ]
    ) [ ] files;

  flatten = list: builtins.foldl' (acc: system: acc ++ system) [ ] list;
  mkSecrets = systems: builtins.listToAttrs (flatten systems);
in
mkSecrets [
  (mkSystem null allSystems [
    "nebulaCA"
    "nixCacheDiogotcReadTokenNetrc"
  ])

  (mkSystem null personalSystems [
    "caidoCaPrivateKey"
    "heroisDoMarWireguardPrivateKey"
  ])

  (mkSystem null (personalSystems ++ [ broSystem ]) [
    "frpAuthEnv"
  ])

  (mkSystem null
    [
      broSystem
      heraSystem
    ]
    [
      "musicAssistantAppSecrets"
    ]
  )

  (mkSystem "apollo"
    [ apolloSystem ]
    [
      "nebulaCert"
      "nebulaKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
    ]
  )

  (mkSystem "athena"
    [ athenaSystem ]
    [
      "autheliaJwtSecret"
      "autheliaLdapPassword"
      "autheliaOidcHmacSecret"
      "autheliaOidcIssuerPrivateKey"
      "autheliaSessionSecret"
      "autheliaSmtpPassword"
      "autheliaStorageEncryptionKey"
      "autoUpgradeHealthchecksUrl"
      "chhotoUrlEnv"
      "cloudflareToken"
      "dtcLabsCredentialsJson"
      "dtcLabsEnv"
      "dtcLabsTokenJson"
      "healthchecksUrl"
      "istDiscordBotToken"
      "lldapAdminPassword"
      "lldapEnv"
      "meilisearchMasterKey"
      "nebulaCert"
      "nebulaKey"
      "nixpkgsBuildFailureNotifierEnv"
      "nixpkgsBuildFailureNotifierHealthchecksUrl"
      "pocketGrimoireAppSecret"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
      "tritonBotEnv"
      "umamiAppSecret"
      "wastebinEnv"
    ]
  )

  (mkSystem "bacchus"
    [ bacchusSystem ]
    [
      "nebulaCert"
      "nebulaKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
      "wireguardClientPrivateKey"
    ]
  )

  (mkSystem "bro"
    [ broSystem ]
    [
      "autoUpgradeHealthchecksUrl"
      "cloudflareToken"
      "hassSecrets"
      "healthchecksUrl"
      "nebulaCert"
      "nebulaKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
      "wireguardServerPrivateKey"
    ]
  )

  (mkSystem "feb"
    [ febSystem ]
    [
      "autoUpgradeHealthchecksUrl"
      "cloudflareToken"
      "hassSecrets"
      "healthchecksUrl"
      "nebulaCert"
      "nebulaKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
    ]
  )

  (mkSystem "gammal"
    [ gammalSystem ]
    [
      "nebulaCert"
      "nebulaKey"
      "titaHashedPassword"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
    ]
  )

  (mkSystem "hera"
    [ heraSystem ]
    [
      "altUrlsDiscordBotEnv"
      "autoUpgradeHealthchecksUrl"
      "bazarrOpensubtitlesPassword"
      "bazarrOpensubtitlesUsername"
      "cloudflareToken"
      "continuwuityClientSecret"
      "dawarichEnv"
      "dawarichSecretKeyBase"
      "diskstationSambaCredentials"
      "fireflyAppKey"
      "fireflyAutoDataImporterEnv"
      "fireflyAutoDataImporterHealthchecksUrl"
      "fireflyDataImporterEnv"
      "hassSecrets"
      "healthchecksUrl"
      "immichClientSecret"
      "immichSmtpPassword"
      "iotLocalApPassword"
      "istDelegateElectionFenixSecret"
      "nebulaCert"
      "nebulaKey"
      "nextcloudClientSecret"
      "nextcloudSecrets"
      "paperlessClientSecret"
      "radarrApiKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
      "rethinkMqttPassword"
      "sonarrApiKey"
      "transmissionProxySshConfig"
      "transmissionProxySshPassword"
      "wireguardServerPrivateKey"
    ]
  )

  (mkSystem "phobos"
    [ phobosSystem ]
    [
      "atticdEnvVariables"
      "autoUpgradeHealthchecksUrl"
      "cloudflareToken"
      "grafanaAdminPassword"
      "healthchecksEmailPassword"
      "healthchecksSecretKey"
      "healthchecksTelegramToken"
      "healthchecksUrl"
      "infraKeyvalEnv"
      "nebulaCert"
      "nebulaKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
    ]
  )

  (mkSystem "zeus"
    [ zeusSystem ]
    [
      "autoUpgradeHealthchecksUrl"
      "cloudflareToken"
      "healthchecksUrl"
      "nebulaCert"
      "nebulaKey"
      "resticHealthchecksUrl"
      "resticPassword"
      "resticSshConfig"
      "resticSshKey"
      "smtp2goPassword"
    ]
  )
]
