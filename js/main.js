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