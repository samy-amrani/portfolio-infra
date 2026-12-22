@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # Scripts lancés à la main : l'affichage en couleur est voulu
        'PSAvoidUsingWriteHost',
        # Mot de passe aléatoire généré en mémoire, jamais écrit ni affiché
        'PSAvoidUsingConvertToSecureStringWithPlainText',
        # Petites fonctions internes, appelées par un script qui gère déjà -WhatIf ou -Nettoyer
        'PSUseShouldProcessForStateChangingFunctions'
    )
}
