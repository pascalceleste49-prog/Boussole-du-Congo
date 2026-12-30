/* =========================================
   DARK MODE AVEC LOCALSTORAGE
========================================= */

const themeToggle = document.getElementById("theme-toggle");
const themeIcon = document.getElementById("theme-icon");

/*
    Vérifier le thème sauvegardé
*/

const savedTheme = localStorage.getItem("theme");

if (savedTheme === "dark") {
    document.body.classList.add("dark-mode");

    themeIcon.classList.remove("bi-moon-fill");
    themeIcon.classList.add("bi-sun-fill");
}


/*
    Changer de thème
*/

themeToggle.addEventListener("click", () => {

    const changerTheme = () => {
    
        document.body.classList.toggle("dark-mode");
    
    
        /*
            Vérifier si le dark mode est actif
        */
    
        if (document.body.classList.contains("dark-mode")) {
    
            localStorage.setItem("theme", "dark");
    
            themeIcon.classList.remove("bi-moon-fill");
            themeIcon.classList.add("bi-sun-fill");
    
        } else {
    
            localStorage.setItem("theme", "light");
    
            themeIcon.classList.remove("bi-sun-fill");
            themeIcon.classList.add("bi-moon-fill");
        }
    };

    const sansAnimation = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

    // Navigateur ancien ou animations désactivées : changement direct
    if (sansAnimation || !document.startViewTransition) {
        changerTheme();
        return;
    }

    // Le nouveau thème se dévoile en cercle à partir du bouton
    const bouton = themeToggle.getBoundingClientRect();
    const x = bouton.left + bouton.width / 2;
    const y = bouton.top + bouton.height / 2;
    const rayon = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));

    document.startViewTransition(changerTheme).ready.then(() => {
        document.documentElement.animate(
            { clipPath: [`circle(0 at ${x}px ${y}px)`, `circle(${rayon}px at ${x}px ${y}px)`] },
            { duration: 700, easing: "ease-in-out", pseudoElement: "::view-transition-new(root)" }
        );
        themeIcon.animate(
            { transform: ["rotate(-180deg) scale(0)", "rotate(0) scale(1)"] },
            { duration: 500, easing: "ease-out" }
        );
    });
});
/* =========================================
   COMPTEURS ANIMÉS
========================================= */

const chiffresSection = document.getElementById("chiffres");

const personnesCompteur =
    document.getElementById("personnes-compteur");

const projetsCompteur =
    document.getElementById("projets-compteur");

const partenairesCompteur =
    document.getElementById("partenaires-compteur");


if (chiffresSection){
    function animateCounter(element, target, duration = 2000) {

        let start = 0;

        const increment = target / (duration / 20);

        const counter = setInterval(() => {

            start += increment;

            if (start >= target) {
                start = target;
                clearInterval(counter);
            }

            element.textContent = Math.floor(start);

        }, 20);
    }


    /*
        Observer la section
    */

    const observer = new IntersectionObserver((entries) => {

        if (entries[0].isIntersecting) {

            animateCounter(personnesCompteur, 50);
            animateCounter(projetsCompteur, 30);
            animateCounter(partenairesCompteur, 15);

            // Évite de relancer l'animation
            observer.disconnect();
        }

    }, {
        threshold: 0.4
    });


    observer.observe(chiffresSection);

}
// /* =========================================
//    FADE-IN AVEC INTERSECTION OBSERVER
// ========================================= */

// document.addEventListener("DOMContentLoaded", () => {

//     const elements = document.querySelectorAll(".fade-in");

//     if (elements.length === 0) {
//         return;
//     }

//     const observer = new IntersectionObserver(
//         (entries, observer) => {

//             entries.forEach((entry) => {

//                 if (entry.isIntersecting) {

//                     entry.target.classList.add("visible");

//                     // On arrête d'observer après l'apparition
//                     observer.unobserve(entry.target);
//                 }

//             });

//         },
//         {
//             threshold: 0.1
//         }
//     );

//     elements.forEach((element) => {
//         observer.observe(element);
//     });

// });
document.addEventListener("DOMContentLoaded", function () {

    console.log("JavaScript chargé");

    const elements = document.querySelectorAll(".fade-in");

    console.log("Éléments trouvés :", elements.length);

    const observer = new IntersectionObserver(
        function (entries) {

            entries.forEach(function (entry) {

                if (entry.isIntersecting) {

                    console.log("Animation :", entry.target);

                    entry.target.classList.add("visible");

                    observer.unobserve(entry.target);
                }

            });

        },
        {
            threshold: 0.1
        }
    );

    elements.forEach(function (element) {
        observer.observe(element);
    });

});

// Bouton "Retour en haut"

const backToTopButton = document.getElementById("back-to-top");
if (backToTopButton) {
    window.addEventListener("scroll", () => {
        if (window.scrollY > 300) {
            backToTopButton.classList.add("visible");
        } else {
            backToTopButton.classList.remove("visible");
        }
    });
    backToTopButton.addEventListener("click", function () {
        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    });
}

// // Faire un don
// let pays = document.getElementById("pays").value;
// function payer() {
//     if (pays === "france") {
//         window.location.href = "https://login.remitly.com/u/signup/identifier?state=hKFo2SB2eGdsQUhVelM0SHBZQU9aM0hIYXhpek94UlBiM0VITaFur3VuaXZlcnNhbC1sb2dpbqN0aWTZIEVKeHNwZHJhYmZCV2FJMDJnY01MN25vektlR2JEM0pHo2NpZNkgcnduQVlPaThUb05KTjM3OUVnMnViZUltb1YyelQ1dG8&ui_locales=fr"

//     }
//     else if(pays === "senegal" || pays === "algerie" || pays === "angola"){
//         window.location.href = "../sorry.html"
//     }
// }


// document.addEventListener("DOMContentLoaded", function () {

//     const form = document.querySelector("#formulaire_benevole form");

//     const nom = document.getElementById("name");
//     const prenom = document.getElementById("firstname");
//     const pays = document.getElementById("pays");
//     const telephone = document.getElementById("phone");
//     const email = document.getElementById("email");
//     const message = document.getElementById("message");

//     form.addEventListener("submit", function (event) {

//         event.preventDefault();

//         // Récupération des valeurs
//         let nomValue = nom.value.trim();
//         let prenomValue = prenom.value.trim();
//         let paysValue = pays.value;
//         let telephoneValue = telephone.value.trim();
//         let emailValue = email.value.trim();
//         let messageValue = message.value.trim();

//         // Expressions régulières
//         let emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
//         let telephoneRegex = /^\+?[0-9\s().-]{7,20}$/;

//         // Vérification des champs
//         if (nomValue === "") {
//             alert("Veuillez saisir votre nom.");
//             nom.focus();
//             return;
//         }

//         if (prenomValue === "") {
//             alert("Veuillez saisir votre prénom.");
//             prenom.focus();
//             return;
//         }

//         if (paysValue === "") {
//             alert("Veuillez sélectionner votre pays.");
//             pays.focus();
//             return;
//         }

//         if (!telephoneRegex.test(telephoneValue)) {
//             alert("Veuillez saisir un numéro de téléphone valide.");
//             telephone.focus();
//             return;
//         }

//         if (!emailRegex.test(emailValue)) {
//             alert("Veuillez saisir une adresse e-mail valide.");
//             email.focus();
//             return;
//         }

//         if (messageValue === "") {
//             alert("Veuillez saisir un message.");
//             message.focus();
//             return;
//         }

//         // Si toutes les vérifications sont réussies
//         alert("Votre formulaire a été vérifié avec succès !");

//         form.reset();

//     });

// });




document.addEventListener("DOMContentLoaded", function () {

    const form = document.querySelector("#formulaire_benevole form");

    if (form) {

        const nom = document.getElementById("name");
        const prenom = document.getElementById("firstname");
        const pays = document.getElementById("pays");
        const telephone = document.getElementById("phone");
        const email = document.getElementById("email");
        const message = document.getElementById("message");

        function afficherErreur(champ, texte) {
            let erreur = document.createElement("small");
            erreur.className = "erreur";
            erreur.textContent = texte;

            champ.insertAdjacentElement("afterend", erreur);
        }

        form.addEventListener("submit", function (event) {

            event.preventDefault();

            document.querySelectorAll(".erreur").forEach(function (element) {
                element.remove();
            });

            let valide = true;

            let emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            let telephoneRegex = /^\+?[0-9\s().-]{7,20}$/;

            if (nom.value.trim() === "") {
                afficherErreur(nom, "Veuillez saisir votre nom.");
                valide = false;
            }

            if (prenom.value.trim() === "") {
                afficherErreur(prenom, "Veuillez saisir votre prénom.");
                valide = false;
            }

            if (pays.value === "" || pays.value === "default") {
                afficherErreur(pays, "Veuillez sélectionner votre pays.");
                valide = false;
            }

            if (!telephoneRegex.test(telephone.value.trim())) {
                afficherErreur(telephone, "Veuillez saisir un numéro valide.");
                valide = false;
            }

            if (!emailRegex.test(email.value.trim())) {
                afficherErreur(email, "Veuillez saisir une adresse e-mail valide.");
                valide = false;
            }

            if (!valide) {
                return;
            }

        });

    }

});


document.addEventListener("DOMContentLoaded", function () {

    // Fonction commune pour afficher les erreurs
    function afficherErreur(champ, texte) {
        let erreur = document.createElement("small");
        erreur.className = "erreur";
        erreur.textContent = texte;
        champ.insertAdjacentElement("afterend", erreur);
    }

    // Expressions régulières
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    const telephoneRegex = /^\+?[0-9\s().-]{7,20}$/;

    // Fonction pour supprimer les anciennes erreurs
    function supprimerErreurs() {
        document.querySelectorAll(".erreur").forEach(function (element) {
            element.remove();
        });
    }

    // Fonction commune pour ouvrir WhatsApp
    function envoyerWhatsApp(texte) {
        let numeroWhatsApp = "242065829422";

        let url = "https://wa.me/" + numeroWhatsApp
            + "?text=" + encodeURIComponent(texte);

        window.open(url, "_blank");
    }


    // =====================================
    // FORMULAIRE BÉNÉVOLE
    // =====================================

    const formBenevole = document.querySelector("#formulaire_benevole form");

    if (formBenevole) {

        const nom = document.getElementById("name");
        const prenom = document.getElementById("firstname");
        const pays = document.getElementById("pays");
        const telephone = document.getElementById("phone");
        const email = document.getElementById("email");
        const message = document.getElementById("message");

        formBenevole.addEventListener("submit", function (event) {

            event.preventDefault();
            supprimerErreurs();

            let valide = true;

            if (nom.value.trim() === "") {
                afficherErreur(nom, "Veuillez saisir votre nom.");
                valide = false;
            }

            if (prenom.value.trim() === "") {
                afficherErreur(prenom, "Veuillez saisir votre prénom.");
                valide = false;
            }

            if (pays.value === "" || pays.value === "default") {
                afficherErreur(pays, "Veuillez sélectionner votre pays.");
                valide = false;
            }

            if (!telephoneRegex.test(telephone.value.trim())) {
                afficherErreur(telephone, "Numéro de téléphone invalide.");
                valide = false;
            }

            if (!emailRegex.test(email.value.trim())) {
                afficherErreur(email, "Adresse e-mail invalide.");
                valide = false;
            }

            if (!valide) return;

            let texte = `
NOUVELLE INSCRIPTION DE BÉNÉVOLE

Nom : ${nom.value}
Prénom : ${prenom.value}
Pays : ${pays.options[pays.selectedIndex].text}
Téléphone : ${telephone.value}
Email : ${email.value}

Message :
${message.value || "Aucun message supplémentaire."}
            `;

            envoyerWhatsApp(texte);

        });
    }


    // =====================================
    // FORMULAIRE MEMBRES
    // =====================================

    const formMembres = document.querySelector("#formulaire_membres form");

    if (formMembres) {

        const nom1 = document.getElementById("name_m");
        const prenom1 = document.getElementById("firstname_m");
        const pays1 = document.getElementById("pays_m");
        const telephone1 = document.getElementById("phone_m");
        const email1 = document.getElementById("email_m");
        const message1 = document.getElementById("message_m");

        formMembres.addEventListener("submit", function (event) {

            event.preventDefault();
            supprimerErreurs();

            let valide = true;

            if (nom1.value.trim() === "") {
                afficherErreur(nom1, "Veuillez saisir votre nom.");
                valide = false;
            }

            if (prenom1.value.trim() === "") {
                afficherErreur(prenom1, "Veuillez saisir votre prénom.");
                valide = false;
            }

            if (pays1.value === "" || pays1.value === "default") {
                afficherErreur(pays1, "Veuillez sélectionner votre pays.");
                valide = false;
            }

            if (!telephoneRegex.test(telephone1.value.trim())) {
                afficherErreur(telephone1, "Numéro de téléphone invalide.");
                valide = false;
            }

            if (!emailRegex.test(email1.value.trim())) {
                afficherErreur(email1, "Adresse e-mail invalide.");
                valide = false;
            }

            if (!valide) return;

            let texte = `
NOUVELLE DEMANDE D'ADHÉSION - BOUSSOLE DU CONGO

Nom : ${nom1.value}
Prénom : ${prenom1.value}
Pays : ${pays1.options[pays1.selectedIndex].text}
Téléphone : ${telephone1.value}
Email : ${email1.value}

Message :
${message1.value || "Aucun message supplémentaire."}
            `;

            envoyerWhatsApp(texte);

        });
    }

});

/* =========================================
   ANIMATIONS AU CHARGEMENT DE LA PAGE
========================================= */

if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) {

    const apparaitre = (element, delai = 0, depart = "translateY(30px)") => {
        element.animate(
            [{ opacity: 0, transform: depart }, { opacity: 1, transform: "none" }],
            { duration: 700, delay: delai, easing: "ease-out", fill: "backwards" }
        );
    };

    // 1. L'en-tête descend
    const entete = document.querySelector(".top");
    if (entete) apparaitre(entete, 0, "translateY(-30px)");

    // 2. Les textes de la bannière arrivent l'un après l'autre
    document.querySelectorAll(".hero > div > *, #hero > *").forEach((element, i) => {
        apparaitre(element, 200 + i * 150, "translateX(-40px)");
    });

    // 3. Les autres blocs apparaissent quand ils entrent à l'écran
    const observateur = new IntersectionObserver((entrees) => {
        entrees.forEach((entree) => {
            if (!entree.isIntersecting) return;
            entree.target.style.opacity = "";
            apparaitre(entree.target);
            observateur.unobserve(entree.target);
        });
    }, { threshold: 0.1 });

    document.querySelectorAll("main > :not(.hero), body > section:not(#hero), #contacter_dons")
        .forEach((bloc) => {
            bloc.style.opacity = "0";
            observateur.observe(bloc);
        });
}
