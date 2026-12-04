import type { Metadata } from 'next';
import Header from '@/components/common/Header';
import Footer from '@/components/common/Footer';

export const metadata: Metadata = {
  title: 'Supprimer mon compte | boséjour',
  description: 'Comment demander la suppression de votre compte boséjour et des données associées.',
};

// Page publique exigée par Google Play : la suppression doit pouvoir être demandée sans installer l'application.
export default function SupprimerMonComptePage() {
  const mailto = 'mailto:support@bosejour.ci?subject=Suppression%20de%20mon%20compte';

  return (
    <div className="min-h-screen">
      <Header />
      <main className="container mx-auto px-4 py-12 max-w-3xl space-y-8">
        <h1 className="text-3xl font-bold">Supprimer mon compte boséjour</h1>

        <section>
          <h2 className="text-lg font-bold mb-2 text-primary">Depuis l’application</h2>
          <ol className="list-decimal pl-5 space-y-1">
            <li>Ouvrez l’application boséjour et connectez-vous.</li>
            <li>Allez dans l’onglet « Compte ».</li>
            <li>Touchez « Supprimer mon compte », puis confirmez.</li>
          </ol>
        </section>

        <section>
          <h2 className="text-lg font-bold mb-2 text-primary">Sans l’application</h2>
          <p>
            Écrivez à <a className="underline font-semibold" href={mailto}>support@bosejour.ci</a> depuis l’adresse e-mail
            de votre compte, avec pour objet « Suppression de mon compte ». Une vérification de votre identité peut vous
            être demandée.
          </p>
        </section>

        <section>
          <h2 className="text-lg font-bold mb-2 text-primary">Ce qui est effacé</h2>
          <p>
            Votre nom, vos coordonnées, votre photo, votre pièce d’identité et vos autres documents, vos coordonnées
            bancaires, vos préférences, vos favoris et vos notifications. Le compte est désactivé et rendu anonyme.
          </p>
        </section>

        <section>
          <h2 className="text-lg font-bold mb-2 text-primary">Ce qui est conservé</h2>
          <p>
            Les réservations, paiements et factures sont conservés pendant la durée imposée par les obligations légales et
            comptables (10 ans), comme l’indique notre <a className="underline" href="/confidentialite">politique de confidentialité</a>.
          </p>
        </section>

        <section>
          <h2 className="text-lg font-bold mb-2 text-primary">Avant de supprimer</h2>
          <p>
            Une réservation en cours ou à venir doit d’abord être annulée ou terminée. Un compte partenaire qui gère des
            établissements se supprime après leur retrait : écrivez à support@bosejour.ci.
          </p>
        </section>
      </main>
      <Footer />
    </div>
  );
}
