class ContactsController < ApplicationController
  def create
    @ecole = Ecole.find(params[:ecole_id])
    @contact = @ecole.contacts.new(contact_params)
    @contact.membre = current_membre
    if @contact.save
      redirect_to @ecole, notice: 'Contact ajouté avec succès.'
    else
      redirect_to @ecole, alert: 'Erreur lors de l\'ajout du contact.'
    end
  end

  private

  def contact_params
    params.expect(contact: [:nom, :prenom, :fonction, :tel])
  end
end