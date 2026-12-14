class MembresController < ApplicationController
  before_action :require_admin
  def index
    @membres = Membre.all
  end
    def new
    @membre = Membre.new
  end
    def create
    @membre = Membre.new(membre_params)
    @membre.role = "terrain"
    if @membre.save
      redirect_to membres_path
    else
      render :new, status: :unprocessable_entity
    end
  end
  private
  def require_admin
    redirect_to root_path, alert: "Accès réservé" unless current_membre.admin?
  end
  def membre_params
    params.expect(membre: [:nom, :prenom, :num, :password])
  end
end