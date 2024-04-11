// Hide powersUI and powersHUD
$("#powersUI").hide();
$("#powersHUD").hide();

// ====================================================================================================
// ====================================== LISTENERS FROM LUA ==========================================
// ====================================================================================================
window.addEventListener('message', function(event) {
  var item = event.data;
  if (item.key === "ui") {
    displayUI(item.value)
  } else if (item.key === "hud") {
    displayHUD(item.value)
  } else if (item.key === "loadUI") {
    loadSelectedPowers(item.selectedPowers)
    loadPowers(item.powers)
    loadStats(item.stats)
    loadSchoolAndLevel(item.job, item.jobGrade, item.schoolProgress, item.level, item.levelProgress)
    prepareDragAndDrop()   
  } else if (item.key === "loadHUD") {
    loadHudSlots(item.slots)
    updateManaBar(item.mana)
  } else if (item.key === "powerUsed") {
    setPowerOnCooldown(item.slot, item.cooldown)
  } else if (item.key === "updateMana") {
    updateManaBar(item.mana)
  }
})

// ====================================================================================================
// ====================================== HTML FUNCTIONS  =============================================
// ====================================================================================================
function displayUI(bool) {
    if (bool) {
        displayHUD(false);
        $("#powersUI").show();
    } else {
      // Set the display to none
        $("#powersUI").hide();
        
        clearSelectedPowers();
        clearPowersLists();
        clearStats();
        clearInfo();
        restoreBtns();
    }
}

function displayHUD(bool) {
    if (bool) {
        $("#powersHUD").show();
    } else {
        $("#powersHUD").hide();
    }
}

function getPowersInRectangles() {
  // This function will return 4 values that are the id of the children objects inside slot1, slot2, slot3 and slot4
  var slot1 = null;
  var slot2 = null;
  var slot3 = null;
  var slot4 = null;

  if (document.getElementById("slot1").children.length > 0) {
    slot1 = document.getElementById("slot1").children[0].id;
  } else {
    //console.log("No hay poder en la ranura 1");
  }

  if (document.getElementById("slot2").children.length > 0) {
    slot2 = document.getElementById("slot2").children[0].id;
  } else {
    //console.log("No hay poder en la ranura 2");
  }

  if (document.getElementById("slot3").children.length > 0) {
    slot3 = document.getElementById("slot3").children[0].id;
  } else {
    //console.log("No hay poder en la ranura 3");
  }

  if (document.getElementById("slot4").children.length > 0) {
    slot4 = document.getElementById("slot4").children[0].id;
  } else {
    //console.log("No hay poder en la ranura 4");
  }

  return [slot1, slot2, slot3, slot4];
}

// ====================================================================================================
// ====================================== LISTENERS FROM HTML =========================================
// ====================================================================================================
$(document).on('keyup', function(event) {
  if (event.which == 27 || event.which == 8) {
      var slots = getPowersInRectangles();

      displayUI(false);
      
      $.post('https://powersHUD/logout', JSON.stringify({
          slot1: slots[0],
          slot2: slots[1],
          slot3: slots[2],
          slot4: slots[3],
      }));
      

      //clearPowersLists();
      //clearSelectedPowers();
      //clearStats();
      //clearInfo();
      //restoreBtns();
  }
});


document.querySelectorAll('.scrlBtn').forEach(item => {
  item.addEventListener('click', event => {
    var container = null;

    // Depending on the item id, it will scroll a different container
    if (item.id === "prevActivePower" || item.id === "nextActivePower") {
      container = document.querySelector('#activePowers');
    } else if (item.id === "prevPasivePower" || item.id === "nextPasivePower") {
      container = document.querySelector('#pasivePowers');
    } else if (item.id === "prevVisualPower" || item.id === "nextVisualPower") {
      container = document.querySelector('#visualPowers');
    }

    var direction = null;

    // If the item has the class prev-btn the direction is left, else is right
    if (item.classList.contains("prev-btn")) {
      direction = "left";
    } else {
      direction = "right";
    }

    const scrollStep = 50; // Ajusta según la cantidad de desplazamiento que deseas

    if (direction === "left") {
      container.scrollLeft -= scrollStep;
    } else {
      container.scrollLeft += scrollStep;
    }
  });
});

// When a button with class upgradeStatBtn is pressed get the type of the stat and send it to the lua
document.querySelectorAll('.upgradeStatBtn').forEach(item => {
  item.addEventListener('click', event => {
    var statType = item.getAttribute("type");
    $.post('https://powersHUD/upgradeStat', JSON.stringify({
      stat: statType
    }));
  });
});

/* ====================================================================================================
====================================== FUNCTIONS FROM HTML ============================================
==================================================================================================== */
function setPowerOnCooldown(slot, cooldown) {
  var cooldownElement = document.getElementById("cooldownSlot" + slot);
  cooldownElement.style.display = "flex";

  cooldownElement.innerHTML = cooldown;
  var interval = setInterval(function() {
    cooldown--;
    cooldownElement.innerHTML = cooldown;
    if (cooldown === 0) {
      clearInterval(interval);
      cooldownElement.style.display = "none";
    }
  }, 1000);
}

function loadHudSlots(slots) {
  if (slots.slot1 !== null) {
    document.getElementById("imgSlot1").style.backgroundImage = "url(img/" + slots.slot1 + ")";
  }
  if (slots.slot2 !== null) {
    document.getElementById("imgSlot2").style.backgroundImage = "url(img/" + slots.slot2 + ")";
  }
  if (slots.slot3 !== null) {
    document.getElementById("imgSlot3").style.backgroundImage = "url(img/" + slots.slot3 + ")";
  }
  if (slots.slot4 !== null) {
    document.getElementById("imgSlot4").style.backgroundImage = "url(img/" + slots.slot4 + ")";
  }
}

function updateManaBar(mana) {
  var maxMana = mana.max;
  var currentMana = mana.current;
  var manaPercentage = (currentMana / maxMana) * 100;

  // Set manaText to currentMana / maxMana
  document.getElementById("manaText").innerHTML = currentMana + "/" + maxMana;

  // Set the width of manaProgBar to manaPercentage
  document.getElementById("manaProgBar").style.width = manaPercentage + "%";
}


function loadPowers(powers) {
  // power structure: {id: "visioninfrarroja", label: "Visión Infrarroja", type: "active", image: "logo.png"}
  // Se debe crear un elemento como el siguiente. Dependiendo si el type es active, passive o visual, se agregará a la lista correspondiente. Las listas son: activePowers, pasivePowers y visualPowers identificadas por id.
  // <div id="visioninfrarroja" class="power" draggable="true" type="active" style="background-image: url(img/logo.png);">Visión Infrarroja</div>

  // Se recorren todos los powers y se crean los elementos
  powers.forEach(power => {
    // Check if theres any power with the same id
    if (document.getElementById(power.id)) {
      //console.log("There's a power with the same id: " + power.id)
    } else {
      var powerElement = document.createElement("div");
      powerElement.id = power.id;
      powerElement.classList.add("power");
      powerElement.setAttribute("draggable", "true");
      powerElement.setAttribute("type", power.type);
      powerElement.style.backgroundImage = "url(img/" + power.icono + ")";
      powerElement.innerHTML = power.nombre;
  
      // Se agrega el elemento a la lista correspondiente
      if (power.type === "active") {
        document.getElementById("activePowers").appendChild(powerElement);
      } else if (power.type === "passive") {
        document.getElementById("pasivePowers").appendChild(powerElement);
      } else if (power.type === "visual") {
        document.getElementById("visualPowers").appendChild(powerElement);
      }
    }
  });
}

function loadSelectedPowers(selectedPowers) {
  // Acá llega selectedPowers que es un array con .slot1, .slot2, .slot3 y .slot4 y cada uno de ellos puede ser null o un objeto de poder que viene de la config
  // Se recorren los slots y se crean los elementos en el respectivo slot, las id son slot1, slot2, slot3 y slot4
  // For selectedPowers.slot1 create a power element and append it to the slot1
  for (const [key, value] of Object.entries(selectedPowers)) {
    if (value !== null) {
      // Check if theres any power with the same id
      if (document.getElementById(value.id)) {
        //console.log("There's a power with the same id: " + value.id)
      } else {
        var powerElement = document.createElement("div");
        powerElement.id = value.id;
        powerElement.classList.add("selectedPower");
        powerElement.setAttribute("draggable", "true");
        powerElement.setAttribute("type", value.type);
        powerElement.style.backgroundImage = "url(img/" + value.icono + ")";
        powerElement.innerHTML = value.nombre;
        //console.log("Appending "+ value.id + " to " + key);
        document.getElementById(key).appendChild(powerElement);
      }
    }
  }
}

function loadSchoolAndLevel(job, jobGrade, schoolProgress, level, levelProgress, xp, neededXp) {
  // Se carga el nombre de la escuela y el nivel
  document.getElementById("schoolTitle").innerHTML = "School: " + job + " - Año: " + jobGrade;
  document.getElementById("schoolProgBar").style.width = schoolProgress + "%";

  document.getElementById("levelTitle").innerHTML = "Level: " + level;
  document.getElementById("levelProgBar").style.width = levelProgress + "%";

  // NO SE USA
  //document.getElementById("levelText").innerHTML = xp + "/" + neededXp;
}

function loadStats(stats) {
  var hp = stats.hp;
  var stamina = stats.stamina;
  var energy = stats.energy;
  var ap = stats.ap;
  var ah = stats.ah;

  // Get all the stats elements
  var statElements = document.querySelectorAll('.stat');
  // For each stat element get its type
  statElements.forEach(stat => {
    var statType = stat.getAttribute("type");
    // Depending on the stat type, set the value
    if (statType === "hp") {
      if (hp === 5) {
        stat.style.backgroundColor = "rgb(255, 204, 0)";
        // Hide upgradeHpBtn
        document.getElementById("upgradeHpBtn").style.display = "none";
      } else if (stat.getAttribute("value") <= hp) {
        stat.style.backgroundColor = "rgb(60, 255, 60)";
      }
    } else if (statType === "stamina") {
      if (stamina === 5) {
        stat.style.backgroundColor = "rgb(255, 204, 0)";
        // Hide upgradeStaminaBtn
        document.getElementById("upgradeStaminaBtn").style.display = "none";
      } else if (stat.getAttribute("value") <= stamina) {
        stat.style.backgroundColor = "rgb(60, 255, 60)";
      }
    } else if (statType === "energy") {
      if (energy === 5) {
        stat.style.backgroundColor = "rgb(255, 204, 0)";
        // Hide upgradeEnergyBtn
        document.getElementById("upgradeEnergyBtn").style.display = "none";
      } else if (stat.getAttribute("value") <= energy) {
        stat.style.backgroundColor = "rgb(60, 255, 60)";
      }
    } else if (statType === "ap") {
      if (ap === 5) {
        stat.style.backgroundColor = "rgb(255, 204, 0)";
        // Hide upgradeApBtn
        document.getElementById("upgradeApBtn").style.display = "none";
      } else if (stat.getAttribute("value") <= ap) {
        stat.style.backgroundColor = "rgb(60, 255, 60)";
      }
    } else if (statType === "ah") {
      if (ah === 5) {
        stat.style.backgroundColor = "rgb(255, 204, 0)";
        // Hide upgradeAhBtn
        document.getElementById("upgradeAhBtn").style.display = "none";
      } else if (stat.getAttribute("value") <= ah) {
        stat.style.backgroundColor = "rgb(60, 255, 60)";
      }
    }
  });
}

function clearPowersLists() {
  if (document.getElementById("activePowers").children.length > 0) {
    document.getElementById("activePowers").innerHTML = "";
  }

  if (document.getElementById("pasivePowers").children.length > 0) {
    document.getElementById("pasivePowers").innerHTML = "";
  }

  if (document.getElementById("visualPowers").children.length > 0) {
    document.getElementById("visualPowers").innerHTML = "";
  }
}

function clearSelectedPowers() {
  // If slot1 is not empty, empty it
  if (document.getElementById("slot1").children.length > 0) {
    document.getElementById("slot1").innerHTML = "";
  }
  if (document.getElementById("slot2").children.length > 0) {
    document.getElementById("slot2").innerHTML = "";
  }
  if (document.getElementById("slot3").children.length > 0) {
    document.getElementById("slot3").innerHTML = "";
  }
  if (document.getElementById("slot4").children.length > 0) {
    document.getElementById("slot4").innerHTML = "";
  }
}

function clearStats() {
  var statElements = document.querySelectorAll('.stat');
  statElements.forEach(stat => {
    stat.style.backgroundColor = "rgb(110, 110, 110)";
  });
}

function clearInfo() {
  document.getElementById("schoolTitle").innerHTML = "";
  document.getElementById("schoolProgBar").style.width = "0%";

  document.getElementById("levelTitle").innerHTML = "";
  document.getElementById("levelProgBar").style.width = "0%";
}

function restoreBtns() {
  // Make all buttons with upgradeStatBtn class display flex
  var upgradeStatBtns = document.querySelectorAll('.upgradeStatBtn');
  upgradeStatBtns.forEach(btn => {
    btn.style.display = "flex";
  });
}

function prepareDragAndDrop() {
  $('.power').draggable({
    helper: 'clone', // Permite arrastrar un clon del elemento
    revert: 'invalid',
    start: function (event, ui) {
        $(this).css('opacity', '0.0');
        // Allow to drop it on the .powerRectangle
        $(this).draggable('option', 'revert', true);
        // Set the height: auto;
        $(this).css('height', 'auto');
    },
    stop: function (event, ui) {
        $(this).css('opacity', '1');
        if ($(this).parent().hasClass("powerRectangle") || $(this).parent().hasClass("powersList")) {
            $(this).css('height', '100%');
        }
    }
  });

  $('.powerRectangle').droppable({
    accept: '.power',
    drop: function (event, ui) {
        var draggable = ui.draggable;
        var powerType = draggable.attr("type");
        var targetType = $(this).attr("type");

        // Verificar si el tipo de poder coincide con el tipo de ranura
        if ((targetType === "active" && powerType === "active") ||
            (targetType === "passive" && powerType === "passive") ||
            (targetType === "any" && (powerType === "active" || powerType === "passive")) ||
            (targetType === "visual" && powerType === "visual")) {
            // Verificar si la ranura ya tiene un poder
            if ($(this).children().length > 0) {
                //console.log("Ya hay un poder en esta ranura");
            } else {

              if (((powerType === "active" || powerType === "passive") && targetType === "any") || (powerType === "active" && targetType === "active") || (powerType === "passive" && targetType === "passive") || (powerType === "visual" && targetType === "visual"))
              {
                draggable.appendTo($(this));
                draggable.removeClass("power").addClass("selectedPower");
              } else {
                //console.log("No se puede poner un poder visual en una ranura de poder activo o pasivo");
              }
            }
        }
    }
  });

  $('.selectedPower').draggable({
    helper: 'clone', // Permite arrastrar un clon del elemento
    revert: 'invalid',
    start: function (event, ui) {
        $(this).css('opacity', '0.0');
        // Allow to drop it on the .powerRectangle
        $(this).draggable('option', 'revert', true);
        // Set the height: auto;
        $(this).css('height', 'auto');
    },
    stop: function (event, ui) {
        $(this).css('opacity', '1');
        if ($(this).parent().hasClass("powerRectangle") || $(this).parent().hasClass("powersList")) {
            $(this).css('height', '100%');
        }
    }
  });

  $('.powersList').droppable({
      accept: '.selectedPower',
      drop: function (event, ui) {
        var draggable = ui.draggable;
        var powerType = draggable.attr("type");
        var targetType = $(this).attr("type");

        if ((targetType === "active" && powerType === "active") ||
            (targetType === "passive" && powerType === "passive") ||
            (targetType === "any" && (powerType === "active" || powerType === "passive")) ||
            (targetType === "visual" && powerType === "visual")) {
            // Verificar si la ranura ya tiene un poder
            if (((powerType === "active" || powerType === "passive") && targetType === "any") || (powerType === "active" && targetType === "active") || (powerType === "passive" && targetType === "passive") || (powerType === "visual" && targetType === "visual"))
            {
              draggable.appendTo($(this));
              draggable.removeClass("selectedPower").addClass("power");
            } else {
              //console.log("No se puede poner un poder visual en una ranura de poder activo o pasivo");
            }
        }
    }
  });
}