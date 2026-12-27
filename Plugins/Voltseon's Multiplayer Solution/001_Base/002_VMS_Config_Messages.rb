module VMS
  # Toggle to display or hide player messages. (Set to false to disable)
  SHOW_PLAYER_MESSAGES = true

  # ===========
  # Errors
  # ===========
  # Message displayed when the server is inactive.
  SERVER_INACTIVE_MESSAGE = _INTL("Par che el server no sia ativo...")
  # Message displayed when the player is not connected to the server.
  NOT_CONNECTED_MESSAGE = _INTL("No te son conesso al server.")
  # Message displayed when the server is using a different game.
  DIFFERENT_GAME_MESSAGE = _INTL("Par che sto server usi un altro zogo...")
  # Message displayed when the server is using a different version.
  DIFFERENT_VERSION_MESSAGE = _INTL("Par che sto server usi una version diversa del zogo...")
  # Message displayed for a connection issue.
  CONNECTION_ISSUE_MESSAGE = _INTL("Par che ghe sia un problema de conession...\\wtnp[20]")
  # Basic error message.
  BASIC_ERROR_MESSAGE = _INTL("Xe suceso un eror.")

  # ===========
  # General
  # ===========
  # Message displayed when disconnected from the server. (Set to "" to disable)
  DISCONNECTED_MESSAGE = _INTL("Te son stado disconesso.")
  # Message displayed upon server disconnection.
  SERVER_DISCONNECT_MESSAGE = _INTL("El server te ga disconesso...")
  # Message displayed when attempting to connect to a full cluster.
  CLUSTER_FULL_MESSAGE = _INTL("Par che sto grupo sia za pien...")
  # Message displayed when asking for confirmation to disconnect from the server.
  DISCONNECT_CONFIRMATION_MESSAGE = _INTL("Te son sicuro de voler disconeterte?")

  # ===========
  # Interaction
  # ===========
  # Message displayed when another player wants to interact. {1} is the name of the player initiating the interaction.
  INTERACT_MESSAGE = _INTL("{1} vol far qualcossa con ti!\\wtnp[20]")
  # Message displayed when waiting for the player to say something during interaction. {1} is the name of the player waiting.
  INTERACTION_WAITING_FOR_YOU_MESSAGE = _INTL("{1} xe là che speta che te disi qualcossa...")
  # Message displayed during interaction, prompting for a choice.
  INTERACTION_CHOICE = _INTL("Cossa te vol far?")
  # Message displayed when waiting for the player to say something during interaction. {1} is the name of the player waiting.
  INTERACTION_WAIT_MESSAGE = _INTL("Speto che {1} disi qualcossa...")
  # Message displayed when waiting for the player to respond during interaction. {1} is the name of the player waiting.
  INTERACTION_WAIT_RESPONSE_MESSAGE = _INTL("Speto che {1} rispondi...")
  # Message displayed when waiting for the player to start talking during interaction. {1} is the name of the player waiting.
  INTERACTION_WAIT_SWITCH_MESSAGE = _INTL("Speto che {1} scominzi a parlar...")
  # Message displayed when the other player wants to trade during interaction. {1} is the name of the other player.
  INTERACTION_TRADE_MESSAGE = _INTL("{1} vol far un scambio con ti. \\wt[10]Te ghe sta?")
  # Message displayed when the other player wants to battle during interaction. {1} is the name of the other player, {2} is the battle type.
  INTERACTION_BATTLE_MESSAGE = _INTL("{1} vol far una {2} con ti. \\wt[10]Te ghe sta?", "{1}", "{2}")
  # Message displayed when selecting a battle type.
  SELECT_BATTLE_TYPE_MESSAGE = _INTL("Scegli che tipo de lota:")
  # Battle type names.
  BATTLE_TYPE_SINGLE = _INTL("Lota singola")
  BATTLE_TYPE_DOUBLE = _INTL("Lota dopia")
  # Message displayed when selecting a party size.
  SELECT_PARTY_SIZE_MESSAGE = _INTL("Scegli quanti Pokémon doprar:")
  # Party size options.
  PARTY_SIZE_3 = _INTL("3 Pokémon")
  PARTY_SIZE_4 = _INTL("4 Pokémon")
  PARTY_SIZE_6 = _INTL("6 Pokémon")
  # Message displayed when a player doesn't have enough Pokémon for the selected size.
  NOT_ENOUGH_POKEMON_MESSAGE = _INTL("Un dei zogadori no ga abastanza Pokémon per sta lota.")

  # ===========
  # Interaction (Errors)
  # ===========
  # Message displayed when the interaction is canceled. {1} is the name of the player canceling the interaction.
  INTERACTION_CANCEL_MESSAGE = _INTL("{1} no ga più voia de far gnente con ti. Che pecà...")
  # Message shown when attempting to interact with someone already interacting with another player. {1} represents the name of the player you are trying to interact with.
  ALREADY_INTERACTING_MESSAGE = _INTL("{1} xe za ciapà con un altro.")
  # Message displayed when the other player is busy. {1} is the name of the other player.
  INTERACTION_BUSY_MESSAGE = _INTL("{1} xe ocupà.")
  # Message displayed when a player is engaged in a battle. {1} is the name of the other player.
  IN_A_BATTLE_MESSAGE = _INTL("{1} xe in lota.")
  # Message displayed when a player is engaged in a trade. {1} is the name of the other player.
  IN_A_TRADE_MESSAGE = _INTL("{1} sta fazendo un scambio.")
  # Message displayed when a player disconnects during an interaction. {1} is the name of the player who disconnected.
  PLAYER_DISCONNECT_MESSAGE = _INTL("{1} se ga disconesso...")
  # Message displayed when a player does not respond. {1} is the name of the player who did not respond.
  PLAYER_NO_RESPONSE_MESSAGE = _INTL("{1} no ga risposto.")
  # Message displayed when you or the other player are not able to battle.
  INTERACTION_NO_BATTLE_MESSAGE = _INTL("Ti o l'altro zogador no pol lotar.")

  # ===========
  # Trading
  # ===========
  # Message displayed when the player has no tradable Pokémon.
  NO_TRADABLE_MESSAGE = _INTL("No te ga Pokémon da scambiar.")
  # Message displayed when the trade is canceled by the other player. {1} is the name of the player canceling the trade.
  TRADE_CANCEL_MESSAGE = _INTL("{1} ga deciso de no far el scambio. Che pecà...")
  # Message displayed when the other player has no tradable Pokémon. {1} is the name of the other player.
  OTHER_NO_TRADABLE_MESSAGE = _INTL("{1} no ga Pokémon da scambiar.")
  # Message displayed when waiting for the other player to confirm a trade. {1} is the name of the player waiting.
  TRADE_WAIT_CONFIRM_MESSAGE = _INTL("Speto che {1} scegli un Pokémon...")
  # Message displayed when confirming a trade. {1} is the name of the Pokémon you are offering, and {2} is the name of the Pokémon the other player is offering.
  TRADE_CONFIRMATION_MESSAGE = _INTL("Sicuro de voler scambiar {1} con {2}?")
  # Message displayed when waiting for the other player to accept a trade. {1} is the name of the player waiting.
  TRADE_WAIT_ACCEPT_MESSAGE = _INTL("Speto che {1} disi de sì.")

  # ===========
  # Swap
  # ===========
  # Message displayed when initiating a swap during interaction. {1} is the name of the player being swapped to.
  SWAP_INITIATION_MESSAGE = _INTL("Te vol far qualcossa con {1}!\\wtnp[20]")
  # Message displayed when the other player wants you to talk to them during interaction. {1} is the name of the other player.
  INTERACTION_SWAP_MESSAGE = _INTL("{1} vol che te ghe parli.\\wtnp[20]")

  # ===========
  # Menu
  # ===========
  # Message displayed for menu choices.
  MENU_CHOICES_MESSAGE = _INTL("Cossa te vol far?")
  # Message displayed when entering a cluster ID in the menu.
  MENU_ENTER_CLUSTER_ID_MESSAGE = _INTL("Scrivi el codice del grupo:")
  # Message displayed for an invalid cluster ID in the menu.
  MENU_INVALID_CLUSTER_MESSAGE = _INTL("Codice del grupo no valido.")
  # Message displayed when a cluster is not found, and a new one is created instead.
  MENU_CLUSTER_NOT_FOUND_MESSAGE = _INTL("Grupo no trovà; ne fazo uno novo.")
  # Message displayed when no clusters are available.
  NO_CLUSTERS_AVAILABLE_MESSAGE = _INTL("No ghe xe nissun grupo. Ne fazo uno novo?")
  # Message displayed when selecting a cluster to join.
  SELECT_CLUSTER_MESSAGE = _INTL("Scegli un grupo dove entrar:")

  # ===========
  # Multi Battle
  # ===========
  # Title shown above the lobby browser list.
  MB_MENU_TITLE = _INTL("Sale per lota a quatro")
  # Label for the "create new lobby" option.
  MB_CREATE_LOBBY_OPTION = _INTL("Verzi una sala nova")
  # Shown when no lobbies exist; asks if the player wants to create one.
  MB_NO_LOBBIES_MESSAGE = _INTL("No ghe xe sale per la lota a quatro. Ne fazo una nova?")
  # Prompt asking the player to choose a team.
  MB_SELECT_TEAM_MESSAGE = _INTL("Scegli la tua squadra:")
  # Team and slot label options.
  MB_TEAM_0_SLOT_0 = _INTL("Squadra 0 (Posto A)")
  MB_TEAM_0_SLOT_1 = _INTL("Squadra 0 (Posto B)")
  MB_TEAM_1_SLOT_0 = _INTL("Squadra 1 (Posto A)")
  MB_TEAM_1_SLOT_1 = _INTL("Squadra 1 (Posto B)")
  # Shown when the chosen lobby is already full.
  MB_LOBBY_FULL_MESSAGE = _INTL("Sta sala xe za piena.")
  # Shown when the lobby wait times out.
  MB_LOBBY_TIMEOUT_MESSAGE = _INTL("Xe finì el tempo dela sala.")
  # Shown while waiting for all players to ready up.
  MB_READY_WAIT_MESSAGE = _INTL("Speto che tuti sia pronti...")
  # Shown while waiting for all players to select their Pokémon.
  MB_SELECTION_WAIT_MESSAGE = _INTL("Speto che tuti scegli i Pokémon...")
  # Shown when auto-reassigned to a different slot. {1} is the new slot label.
  MB_SLOT_CONFLICT_MESSAGE = _INTL("Posto ocupà: te son stado spostà a {1}.")
  # Shown when a player disconnects mid-battle. {1} is their name.
  MB_DISCONNECT_BATTLE_MESSAGE = _INTL("{1} se ga disconesso. La lota xe finida.")
  # Shown to indicate that you must already be connected to use Multi Battle.
  MB_NOT_CONNECTED_MESSAGE = _INTL("Te ga de esser conesso a un server per la lota a quatro.")
  # Prompt asking the player to confirm they are ready.
  MB_READY_CONFIRM_MESSAGE = _INTL("Pronto a lotar?")
  # Shown when a player has no eligible Pokémon for the multibattle.
  MB_NO_ELIGIBLE_POKEMON = _INTL("No te ga abastanza Pokémon in forma per partecipar.")
end
